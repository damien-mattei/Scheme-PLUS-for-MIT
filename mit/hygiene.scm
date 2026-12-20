;; hygiene.scm : the macros of Scheme+ in MIT Scheme 12.1

;; Copyright 2026 Damien MATTEI

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;; This file replaces some procedures of the syntaxer of MIT Scheme , in the memory of the running process only. It is loaded
;; before a program or a library that uses Scheme+ is interpreted or compiled ; a compiled program does not need it to run.
;;
;; 1. The free names of a macro. The syntaxer forgets the library of a free name of a macro : it looks it up in the program that
;;    uses the macro. Here the name is followed to the library that defines it : (access name system-global-environment) for a
;;    standard variable , the global name |(library) name| for a variable of another library (the end of each library gives
;;    this name to its variables). So a macro of Scheme+ keeps the standard + in a program that overloads + .
;; 2. A program that defines a name that it also imports , as (overload-operator + ...) does : MIT Scheme refuses it when the
;;    name is used before its definition , and the imported value is lost. Here the name is one variable of the program , that
;;    starts with the imported value , as in Guile and CHICKEN.
;;    A variable defined by a macro under a name of its own gets another name , that the program can not write.
;; 3. The vectors quoted by a macro.
;; 4. The macros defined by a macro : MIT Scheme can not compile them.

(declare (usual-integrations))

(let () ; nothing is defined in the environment of the user

(define global (->environment '()))
(define syn-env (->environment '(runtime syntax environment)))
(define syn-top (->environment '(runtime syntax top-level)))
(define syn-mit (->environment '(runtime syntax mit)))
(define items (->environment '(runtime syntax items)))
(define lib-db (->environment '(runtime library database)))
(define ixports (->environment '(runtime library import/export)))
(define-syntax from
  (syntax-rules () ((_ env name ...) (begin (define name (environment-lookup env 'name)) ...))))
(from syn-env senv-lookup senv-top-level? senv->runtime make-senv runtime-environment->syntactic)
(from syn-top syntactic-closure? syntactic-closure-form syntactic-closure-senv)
(from syn-mit access-item access-item? access-item-name)
(from items var-item var-item? var-item-id constant-item)
(from lib-db r7rs-source-elements library-parsed-contents library-imports library-imports-used library-exports library-name library-db registered-library registered-library? current-library-db library-has? library-environment)
(from ixports list->library-ixport library-ixport-to library-ixport-from library-ixport-from-library)
(from (->environment '(runtime reference-trap)) macro-reference-trap-expression? macro-reference-trap-expression-transformer)
(define environment->library (environment-lookup (->environment '(runtime library loader)) 'environment->library))
(define environment-lookup-macro (environment-lookup (->environment '(runtime environment)) 'environment-lookup-macro))


;; calls procedure on each variable and each constant of the code
(define (walk-scode scode procedure)
  (let walk ((x scode))
    (cond ((scode-lambda? x) (walk (scode-lambda-body x)))
	  ((scode-open-block? x) (walk (scode-open-block-actions x)))
	  ((scode-combination? x) (walk (scode-combination-operator x)) (for-each walk (scode-combination-operands x)))
	  ((scode-conditional? x)
	   (walk (scode-conditional-predicate x)) (walk (scode-conditional-consequent x)) (walk (scode-conditional-alternative x)))
	  ((scode-disjunction? x) (walk (scode-disjunction-predicate x)) (walk (scode-disjunction-alternative x)))
	  ((scode-sequence? x) (for-each walk (scode-sequence-actions x)))
	  ((scode-comment? x) (walk (scode-comment-expression x)))
	  ((scode-declaration? x) (walk (scode-declaration-expression x)))
	  ((macro-reference-trap-expression? x) (walk (macro-reference-trap-expression-transformer x)))
	  ((scode-definition? x) (walk (scode-definition-value x)))
	  ((scode-assignment? x) (walk (scode-assignment-value x)))
	  ((scode-quotation? x) (walk (scode-quotation-expression x)))
	  ((scode-delay? x) (walk (scode-delay-expression x)))
	  ((scode-access? x) (walk (scode-access-environment x)))
	  (else (procedure x)))))


;; ---------- 1. the free names of a macro

;; is the library loaded ? not the one being expanded : asking its environment would expand it again
;; (the environment of the standard libraries , system-global-environment , is #f)
(define libraries-in-expansion '())
(define (loaded? library)
  (and (not (memq library libraries-in-expansion)) (library-has? 'environment library)))

;; (library . name) : where the variable id of the library is defined. It is searched once (the syntaxer asks it for each name of
;; a template) , again when one of the two libraries has been loaded since.
(define sources-loaded (make-key-weak-eqv-hash-table)) ; library -> the names -> (library . name)
(define sources-not-loaded (make-key-weak-eqv-hash-table))
(define (source id library)
  (let* ((names (hash-table-intern! (if (loaded? library) sources-loaded sources-not-loaded) library make-strong-eqv-hash-table))
	 (known (hash-table-ref/default names id #f)))
    (or known
	(let ((s (search-source id library)))
	  (if (loaded? (car s)) (hash-table-set! names id s))
	  s))))
(define (search-source id library)
  (let* ((ix (import-of id library)) (s (and ix (source-of-import ix library))))
    (if (and s (same-value? library id (car s) (cdr s)))
	s
	(cons library id)))) ; defined by the library , even when it is also imported

(define (import-of id library)
  (define (named? i) (eq? (library-ixport-to i) id))
  (or (and (library-has? 'imports library) (find named? (library-imports library)))
      (dropped-import id library)))

(define (source-of-import ix library)
  (let* ((l (registered-library (library-ixport-from-library ix) (library-db library)))
	 (export (find (lambda (e) (eq? (library-ixport-to e) (library-ixport-from ix))) (library-exports l))))
    (source (library-ixport-from (or export ix)) l)))

;; the imports that a compiled library does not load (see with-fewer-imports) are among its property imports-used
(define (dropped-import id library)
  (and (library-name library)
       (not (memq library libraries-in-expansion))
       (library-has? 'imports-used library)
       (find (lambda (i) (eq? (library-ixport-to i) id)) (library-imports-used library))))
(define (lookup-dropped id senv) ; the item of a macro , or #f
  (let* ((env (and (symbol? id) (senv-top-level? senv) (senv->runtime senv)))
	 (library (and env (environment->library env)))
	 (ix (and library (not (environment-bound? env id))
		  (dropped-import id library))))
    (and ix
	 (let ((s (source-of-import ix library)))
	   (environment-lookup-macro (library-environment (car s)) (cdr s))))))

(define (same-value? library id library* id*)
  (or (not (loaded? library)) (not (loaded? library*))
      (let ((env (library-environment library)) (env* (library-environment library*)))
	(or (not (environment-bound? env id)) (not (environment-bound? env* id*))
	    (let ((a (environment-safe-lookup env id)) (b (environment-safe-lookup env* id*)))
	      (or (eqv? a b)
		  (and (macro-reference-trap? a) (macro-reference-trap? b)
		       (eq? (macro-reference-trap-transformer a) (macro-reference-trap-transformer b)))))))))


;; the global name of the variable id , imported or defined by the library , or #f when the library has no such variable (the
;; name is then only a word of the syntax , as then)
(define (global-name id library)
  (let* ((s (source id library)) (l (car s)))
    (cond ((not (and (loaded? l) (environment-bound? (library-environment l) (cdr s)))) #f)
	  ((eq? (library-environment l) global) (cdr s))
	  (else (marked-name l (cdr s))))))

(define (global-item name) (access-item #f name (constant-item #f global)))

(define (resolve id senv user-senv)
  (let ((name (and (senv-top-level? senv)
		   (let ((env (senv->runtime senv)))
		     (cond ((eq? env (senv->runtime user-senv)) #f)
			   ((eq? env global) (and (environment-bound? global id) id)) ; a macro of MIT Scheme
			   ((environment->library env) => (lambda (library) (global-name id library)))
			   (else #f))))))
    (if name (global-item name) (var-item id))))

;; |(library) name| : the name in the library , in the code of a macro made by a macro (4.)
(define (marked-name library id) (string->symbol (string-append (write-to-string (library-name library)) " " (symbol->string id))))
(define (lookup-marked id senv)
  (let ((string (symbol->string id)))
    (and (fix:> (string-length string) 1)
	 (char=? (string-ref string 0) #\()
	 (let* ((port (open-input-string string))
		(name (parameterize ((param:reader-fold-case? #f)) (read port)))
		(library (and (list? name) (registered-library? name (current-library-db))
			      (registered-library name (current-library-db)))))
	   (and library
		(begin
		  (read-char port)
		  (let ((id (string->symbol (read-string (string-length string) port)))
			(library-senv (runtime-environment->syntactic (library-environment library))))
		    (or ((senv-lookup library-senv) id)
			(resolve id library-senv senv)))))))))

(define (lookup-identifier* identifier senv)
  (let loop ((id identifier) (s senv))
    (or ((senv-lookup s) id)
	(lookup-dropped id s)
	(if (syntactic-closure? id)
	    (loop (syntactic-closure-form id) (syntactic-closure-senv id))
	    (or (lookup-marked id senv)
		(resolve id s senv))))))

;; the items of the imported variables of a program or of a library -> its environment : such a name is the same variable as
;; the global name used by a macro
(define imported-items (make-key-weak-eqv-hash-table))

(define (item-key item)
  (cond ((access-item? item) (cons 'global (access-item-name item)))
	((var-item? item)
	 (let* ((env (hash-table-ref/default imported-items item #f))
		(library (and env (environment->library env)))
		(name (and library (global-name (var-item-id item) library))))
	   (if name (cons 'global name) (cons 'variable (var-item-id item)))))
	(else item)))

(define (identifier=?* senv-1 id-1 senv-2 id-2)
  ;; two names of the same code are compared as names : syntax-rules compares each name of a template with all the previous ones
  (if (and (eq? senv-1 senv-2) (symbol? id-1) (symbol? id-2))
      (eq? id-1 id-2)
      (same-item? senv-1 id-1 senv-2 id-2)))
(define (same-item? senv-1 id-1 senv-2 id-2)
  (let ((a (lookup-identifier* id-1 senv-1)) (b (lookup-identifier* id-2 senv-2)))
    (or (eq? a b)
	(let ((a (item-key a)) (b (item-key b)))
	  (and (pair? a) (pair? b) (eq? (car a) (car b)) (eq? (cdr a) (cdr b)))))))

(environment-assign! syn-env 'lookup-identifier lookup-identifier*)
(environment-assign! syn-top 'identifier=? identifier=?*)


;; ---------- 2. a program that defines a name that it imports

;; the definition of MIT Scheme (runtime/syntax-environment.scm) , but a name already used can be defined
(define (make-sealed-senv* env)
  (let ((bound '()) (free '()) (renames '()))
    ;; a variable defined by a macro under a name of its own : another name , that the program can not write
    (define (rename identifier)
      (cond ((symbol? identifier) identifier)
	    ((assq identifier renames) => cdr)
	    (else
	     (let ((name (generate-uninterned-symbol (identifier->symbol identifier))))
	       (set! renames (cons (cons identifier name) renames))
	       name))))
    (define (lookup identifier)
      (cond ((or (assq identifier bound) (assq identifier free)) => cdr)
	    ((syntactic-closure? identifier) #f)
	    ((environment-lookup-macro env identifier))
	    (else
	     (and (environment-bound? env identifier)
		  (let ((item (var-item identifier)))
		    (hash-table-set! imported-items item env)
		    (set! free (cons (cons identifier item) free))
		    item)))))
    (define (store identifier item)
      (let ((binding (assq identifier bound)))
	(if binding
	    (set-cdr! binding item)
	    (begin
	      (set! free (remove (lambda (b) (eq? (car b) identifier)) free))
	      (set! bound (cons (cons identifier item) bound))))))
    (values (make-senv (lambda () 'sealed) (lambda () env) lookup store rename
		       (lambda () `((bound ,bound) (free ,free) (env ,env))))
	    (lambda () (map (lambda (b) (rename (car b))) bound))
	    (lambda () (map car free)))))
(environment-assign! syn-env 'make-sealed-senv make-sealed-senv*)

;; the expression of the imported value of the variable id of the library
(define (imported-value id library)
  (let* ((s (source id library)) (l (car s)))
    (if (eq? (library-environment l) global)
	(make-scode-access global (cdr s))
	(let ((ix (find (lambda (i) (eq? (library-ixport-to i) id)) (library-imports library))))
	  ;; (eval 'name (environment '(only library name))) : the names are global , or of the loader , not of the program
	  (global-call 'eval (library-ixport-from ix)
		       (make-scode-combination
			(global-call 'environment-lookup (global-call '->environment '(runtime library loader)) 'environment)
			(list `(only ,(library-ixport-from-library ix) ,(library-ixport-from ix)))))))))
(define (global-call name . operands) (make-scode-combination (make-scode-access global name) operands))

(define syntax-library-forms (environment-lookup syn-top 'syntax-library-forms))
(define (syntax-library-forms* forms env)
  (let ((library (environment->library env)))
    (fluid-let ((libraries-in-expansion (cons library libraries-in-expansion)))
      (receive (scode bound free) (syntax-library-forms forms env)
	(open-macros! scode env)
	(let ((again (filter (lambda (id) ; imported and defined
			       (and library
				    (find (lambda (i) (eq? (library-ixport-to i) id)) (library-imports library))
				    (eq? (environment-reference-type env id) 'normal)))
			     bound)))
	  (define before (map (lambda (id) (make-scode-assignment id (imported-value id library))) again))
	  (define after
	    (if (and library (library-name library)) (map (lambda (id) (publication id library))
		     (delete-duplicates (if (scode-open-block? scode) (assigned-variables (scode-open-block-actions scode)) '()) eq?)) '()))
	  (values (if (or (pair? before) (pair? after))
		      ;; the definitions of an open block are assignments , after the list of its names
		      (make-scode-open-block
		       (scode-open-block-names scode) (scode-open-block-declarations scode)
		       (make-scode-sequence (append before (list (scode-open-block-actions scode)) after)))
		      scode)
		  bound free))))))

;; every variable defined by a library gets its global name |(library) name| , that is the same variable (not a copy) : a macro of
;; this library , or of a library that imports it , can write it in a program
(define (assigned-variables scode) ; by the definitions of the library , not the names of its macros
  (cond ((scode-sequence? scode) (append-map assigned-variables (scode-sequence-actions scode)))
	((scode-comment? scode) (assigned-variables (scode-comment-expression scode)))
	((and (scode-assignment? scode) (not (macro-reference-trap-expression? (scode-assignment-value scode))))
	 (list (scode-assignment-name scode)))
	((and (scode-definition? scode) (not (macro-reference-trap-expression? (scode-definition-value scode))))
	 (list (scode-definition-name scode)))
	(else '())))
(define (publication id library)
  (make-scode-combination (make-scode-access global 'link-variables)
			  (list global (marked-name library id) (make-scode-the-environment) id)))
(environment-assign! syn-top 'syntax-library-forms syntax-library-forms*)

;; a library that exports such a name : MIT Scheme exported the imported value , not the one of the library
(let ((export-groups ((environment-lookup lib-db 'auto-generator) ((environment-lookup lib-db 'auto-property) 'export-groups))))
  ((environment-lookup lib-db 'define-automatic-property) 'export-groups '(parsed-exports bound-names imports library) #f
   (lambda (parsed-exports bound-names imports library)
     (export-groups parsed-exports bound-names
		    (remove (lambda (i) (memq (library-ixport-to i) bound-names)) imports)
		    library))))



;; the imports of a compiled library : MIT Scheme copies each imported name in the environment of the library when it is loaded ,
;; and it needs 2 seconds for the 70 libraries of Scheme+ , that import all the names of (scheme ...). Only the names used , or
;; written in the source (in a macro) , are loaded. The others can be written by a macro with the help of a procedure of another
;; library : they are kept apart , for lookup-identifier* , in the
;; list imports-used , that MIT Scheme does not read when it loads the library.
(define scode (->environment '(runtime library scode)))
(from scode r7rs-source->scode-file r7rs-scode-file-elements make-r7rs-scode-file make-scode-library scode-library-metadata
      scode-library-contents)
(define (written-names library code)
  (let ((written (make-strong-eqv-hash-table)))
    (walk-scode code (lambda (x) (if (scode-variable? x) (hash-table-set! written (scode-variable-name x) #t))))
    (let note ((x (library-parsed-contents library)))
      (cond ((pair? x) (note (car x)) (note (cdr x)))
	    ((vector? x) (vector-for-each note x))
	    ((symbol? x) (hash-table-set! written x #t))))
    written))
(define (with-fewer-imports element library)
  (if (and (library-name library)
	   (every (lambda (part) (eq? (car part) 'begin)) (library-parsed-contents library))) ; not with include
      (let* ((metadata (scode-library-metadata element))
	     (used (cdr (assq 'imports-used (cdr metadata))))
	     (written (written-names library (scode-library-contents element))))
	(define (kept? i)
	  (or (member i used) (hash-table-ref/default written (library-ixport-to (list->library-ixport i)) #f)))
	(make-scode-library
	 (cons (car metadata)
	       (map (lambda (entry)
		      (case (car entry)
			((imports) (cons 'imports (filter kept? (cdr entry))))
			((imports-used)
			 (append entry (remove kept? (cdr (assq 'imports (cdr metadata))))))
			(else entry)))
		    (cdr metadata)))
	 (scode-library-contents element)))
      element))
(environment-assign! scode 'r7rs-source->scode-file
  (lambda (source)
    (make-r7rs-scode-file
     (map with-fewer-imports (r7rs-scode-file-elements (r7rs-source->scode-file source)) (r7rs-source-elements source)))))


;; ---------- 3. the vectors quoted by a macro

;; MIT Scheme 12.1 does not remove the syntactic closures from the vectors quoted by a macro : '#(a b) in a template gave a
;; vector of closures , that can not be compiled
(define (strip-syntactic-closures* object)
  (let ((seen (make-key-weak-eqv-hash-table)))
    (let loop ((object object))
      (cond ((or (pair? object) (vector? object))
	     (if (not (hash-table-ref/default seen object #f))
		 (begin
		   (hash-table-set! seen object #t)
		   (if (pair? object)
		       (begin (set-car! object (loop (car object))) (set-cdr! object (loop (cdr object))))
		       (do ((i 0 (+ i 1))) ((= i (vector-length object)))
			 (let* ((old (vector-ref object i)) (new (loop old)))
			   (if (not (eq? old new)) (vector-set! object i new)))))))
	     object)
	    ((syntactic-closure? object) (loop (syntactic-closure-form object)))
	    (else object)))))
;; quote keeps the old procedure : it is made again , with the definition of MIT Scheme (runtime/mit-syntax.scm)
(environment-assign! syn-top 'strip-syntactic-closures strip-syntactic-closures*)
(environment-define-macro
 global 'quote
 ((environment-lookup (->environment '(runtime syntax low)) 'spar-classifier-item)
  (eval '(delay
	   (spar-call-with-values constant-item
	     (spar-subform)
	     (spar-push spar-arg:ctx)
	     (spar-subform (spar-push-value strip-syntactic-closures spar-arg:form))
	     (spar-match-null)))
	syn-mit)))
;; ---------- 4. the macros defined by a macro

;; The code of a macro made with syntax-rules has its patterns and templates as constants. When the macro is defined by another
;; macro , they contain identifiers closed in an environment (syntactic closures) , that can not be written in a compiled file.
;; After the expansion , each one is replaced by a symbol , that means the same in the library :
;; - its name , when no other identifier of the macro has this name ;
;; - |(library) name| for a name of another library , or of this one when its name is taken ;
;; - a new name for a local variable whose name is taken.
(define (open-macros! scode env)
  (cond ((scode-open-block? scode) (open-macros! (scode-open-block-actions scode) env))
	((scode-sequence? scode) (for-each (lambda (s) (open-macros! s env)) (scode-sequence-actions scode)))
	((scode-comment? scode) (open-macros! (scode-comment-expression scode) env))
	((scode-definition? scode) (open-macro! (scode-definition-value scode) env))
	((scode-assignment? scode) (open-macro! (scode-assignment-value scode) env))))

;; a macro is the trap made of a call of er-macro-transformer->expander ... on the procedure and the environment
(define (open-macro! value env)
  (if (macro-reference-trap-expression? value)
      (let ((constants (constants-of (macro-reference-trap-expression-transformer value))))
	(if (pair? constants)
	    (let ((taken (make-strong-eqv-hash-table)) ; name -> identifier : a symbol , or (name . environment)
		  (names '()))			       ; ((identifier . symbol) ...)
	      (define (note-symbols x)
		(cond ((pair? x) (note-symbols (car x)) (note-symbols (cdr x)))
		      ((symbol? x) (hash-table-set! taken x x))))
	      (define (symbol-of closure)
		(let* ((id+senv (innermost closure)) (id (car id+senv)) (senv (cdr id+senv))
		       (known (find (lambda (n) (and (eq? (caar n) id) (eq? (cdar n) senv))) names)))
		  (if known
		      (cdr known)
		      (let ((symbol (choose-symbol id senv env taken)))
			(hash-table-set! taken symbol id+senv)
			(set! names (cons (cons id+senv symbol) names))
			symbol))))
	      (define (replace! x)
		(if (pair? x)
		    (begin
		      (if (syntactic-closure? (car x)) (set-car! x (symbol-of (car x))) (replace! (car x)))
		      (if (syntactic-closure? (cdr x)) (set-cdr! x (symbol-of (cdr x))) (replace! (cdr x))))))
	      (for-each note-symbols constants)
	      (for-each replace! constants))))))

(define (innermost closure)
  (let ((form (syntactic-closure-form closure)))
    (if (syntactic-closure? form) (innermost form) (cons form (syntactic-closure-senv closure)))))

(define (choose-symbol id senv env taken)
  (let* ((runtime (and (senv-top-level? senv) (senv->runtime senv)))
	 (library (and runtime (environment->library runtime)))
	 (bound? (and runtime (or ((senv-lookup senv) id) (environment-bound? runtime id))))
	 (marked (if (and bound? library (library-name library)) (marked-name library id) id)))
    (cond ((and bound? (not (eq? runtime env)) (not (eq? runtime global))) marked)
	  ((not (hash-table-ref/default taken id #f)) id)
	  (bound? marked)
	  (else (let loop ((n 1))
		  (let ((new (symbol id "." n)))
		    (if (hash-table-ref/default taken new #f) (loop (+ n 1)) new)))))))

;; the lists quoted in the code that contain a syntactic closure
(define (constants-of scode)
  (let ((found '()))
    (define (closure-in? x)
      (if (pair? x) (or (closure-in? (car x)) (closure-in? (cdr x))) (syntactic-closure? x)))
    (walk-scode scode (lambda (x) (if (and (pair? x) (closure-in? x)) (set! found (cons x found)))))
    found))

) ; end let
