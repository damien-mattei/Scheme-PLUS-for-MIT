;; Translated from Scheme+ for CHICKEN (parser-common.scm) for MIT Scheme.
;; parser-common.scm

;; What the two parsers of Scheme+ for MIT Scheme share : curly-infix2prefix4mit.scm (SRFI 105 , curly infix) and
;; sweet-infix2prefix4mit.scm (SRFI 110 , sweet-expressions) : the type annotation , the imports of the converted program ,
;; the check of the assignments , the header of the file.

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


(define-library (SRFI-105 parser-common)

  (import
	(except (scheme base) case cond do unless when)
	(scheme case-lambda)
	(scheme char)
	(scheme complex)
	(scheme cxr)
	(scheme eval)
	(scheme file)
	(scheme inexact)
	(scheme lazy)
	(scheme process-context)
	(scheme read)
	(scheme write)
	(Scheme+ mit-compat)
	(only (SRFI-105 annot+) annot-and-loops init-annot-data remove-types-and-annotation-markers insert-top-level-markers-in-module)
	(SRFI-105 mit-types)
	(only (srfi 69)
	      make-hash-table)
	(only (srfi 1)
	      cons* filter)
	(only (mit legacy runtime)
	      param:reader-fold-case? string-prefix? ->environment environment-lookup load-option symbol-append)
	(only (Scheme+ mit-names)
	      string-index)
	(rename (only (mit legacy runtime) declare) (declare mit-declare)))

  (export
	annotate-or-remove-types
	check-assignments
	skip-header
	count-lines)

  (begin

(mit-declare (usual-integrations
    fxquotient fxremainder))



(define stderr (current-error-port))
(define stdout (current-output-port))

;; the tables of the type annotation , created by init-annot-data
(define ovrld-ht #f)
(define ovrld-ht-n-arity #f)
(define ovrld-ht-proc #f)
(define annot-ht-lst #f)


;; MIT Scheme : the flonum and fixnum operations written by the type annotation (fl+ , fx* ...) are given to the final pass
;; (SRFI-105/mit-types.sld) ; the converter imports the names that this pass writes. The environment variable
;; SCHEME_PLUS_MIT_NO_FINAL set : the converted code without the final pass , nor the change of the imports (the code of
;; Racket : for the oracles).


;; the type annotation when a pragma ANNOTATION-ON has been read in the file (annot-on-read? : get-annot-on-read of the
;; reader) , otherwise only the removal of the type forms and of the markers of the pragmas.
;; The annotation gets a module (module name mit form ...) : the forms of a program , or the forms of the body of
;; a library (define-library name (import ...) (export ...) form ... (begin form ...)) ; the library is made again with
;; its declarations , the import of the names used by the final pass , and the forms annotated in a begin.
;; A program gets the import of these names as its first form. A file that is a single (module name lang form ...)
;; (the modules of Racket of the tests of the converter) is given to the annotation as it is , as in Guile.
(define (annotate-or-remove-types forms-read annot-on-read?)
  (define forms (insert-top-level-markers-in-module forms-read))
  (define no-final? (get-environment-variable "SCHEME_PLUS_MIT_NO_FINAL"))
  (define (library-form? f) (and (pair? f) (eq? (car f) 'define-library) (pair? (cdr f))))
  (define (declaration? d) (and (pair? d) (memq (car d) '(import export include include-ci include-library-declarations
							       cond-expand))))
  (define (final-pass body) (if no-final? body (mit-final-pass body)))
  (define (imports) (if no-final? '() (mit-imports))) ; after the final pass
  (define (annotate body-forms)
    (init-annot-data ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)
    (let ((annotated (annot-and-loops `(module aschemeplusprogram mit ,@body-forms)
			    ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)))
      (final-pass (cdddr annotated)))) ; remove the envelope : keep the forms
  (define (module-form? f) (and (list? f) (pair? f) (eq? (car f) 'module) (pair? (cdr f)) (pair? (cddr f))))
  (define (converted)
  (cond ((null? forms) '()) ; only pragmas , no code
	((and annot-on-read? (null? (cdr forms)) (module-form? (car forms)))
	 (init-annot-data ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)
	 (let ((annotated (annot-and-loops (car forms) ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)))
	   (list `(,(car annotated) ,(cadr annotated) ,(caddr annotated) ,@(final-pass (cdddr annotated))))))
	(annot-on-read?
	 (if (and (null? (cdr forms)) (library-form? (car forms)))
	     (let* ((lib (car forms))
		    (decls (filter declaration? (cddr lib)))
		    ;; the forms of the body : the elements of the begin forms , the other forms (markers of pragmas)
		    (body (apply append (map (lambda (d) (cond ((declaration? d) '())
							       ((and (pair? d) (eq? (car d) 'begin)) (cdr d))
							       (else (list d))))
					     (cddr lib))))
		    (annotated (annotate body))
		    (more (imports)))
	       (list `(define-library ,(cadr lib) ,@decls ,@(if (null? more) '() (list `(import ,@more)))
		       (begin ,@annotated))))
	     (let* ((annotated (annotate forms))
		    (more (imports)))
	       (if (null? more)
		   annotated
		   (cons `(import ,@more) annotated)))))
	(else
	 (remove-types-and-annotation-markers forms))))
  (if no-final? (converted) (with-usual-integrations (imports-without-scheme+-names (converted)))))


;; MIT Scheme refuses a name given by two imports with two values , and (Scheme+) gives its own define , if , do , when ,
;; unless and declare : in each (import ...) of a program or of a library , the names that the libraries of Scheme+ give are
;; excluded from the other import sets : (import (scheme base) (Scheme+)) is written
;; (import (except (scheme base) declare define do if unless when) (Scheme+)).
;; An overload needs nothing here : (overload-operator + ...) defines the name in the program (mit/hygiene.scm).

(define library-database (->environment '(runtime library database)))
(define library-ixports (->environment '(runtime library import/export)))
(define registered-library? (environment-lookup library-database 'registered-library?))
(define registered-library (environment-lookup library-database 'registered-library))
(define library-exports (environment-lookup library-database 'library-exports))
(define current-library-db (environment-lookup library-database 'current-library-db))
(define library-ixport-to (environment-lookup library-ixports 'library-ixport-to))
(define library-ixport-from (environment-lookup library-ixports 'library-ixport-from))
(define library-ixport-from-library (environment-lookup library-ixports 'library-ixport-from-library))

;; the names of an import set : ((name library . name-in-the-library) ...) , the library is the one that defines the name ;
;; empty for a library that is not found (a library of the user : its conflicts are reported by MIT Scheme)
(define (import-set-names s)
  (define (modified? s) (and (list? s) (memq (car s) '(only except prefix rename)) (pair? (cdr s)) (pair? (cadr s))))
  (cond ((not (and (list? s) (pair? s))) '())
	((modified? s)
	 (let ((names (import-set-names (cadr s))) (args (cddr s)))
	   (case (car s)
	     ((only) (filter (lambda (n) (memq (car n) args)) names))
	     ((except) (filter (lambda (n) (not (memq (car n) args))) names))
	     ((prefix) (map (lambda (n) (cons (symbol-append (car args) (car n)) (cdr n))) names))
	     (else (map (lambda (n) (let ((p (assq (car n) args))) (if p (cons (cadr p) (cdr n)) n))) names)))))
	((guard (e (#t #f)) (registered-library? s (current-library-db)))
	 (map (lambda (x) (cons* (library-ixport-to x) (library-ixport-from-library x) (library-ixport-from x)))
	      (library-exports (registered-library s (current-library-db)))))
	(else '())))

(define (import-set-library s)
  (if (and (list? s) (pair? s) (memq (car s) '(only except prefix rename)) (pair? (cdr s)) (pair? (cadr s)))
      (import-set-library (cadr s))
      s))

(define (scheme+-set? s) (let ((l (import-set-library s))) (and (pair? l) (eq? (car l) '|Scheme+|))))

(define (imports-without-scheme+-names forms)
  (define (import? f) (and (list? f) (pair? f) (eq? (car f) 'import)))
  (define (rewritten forms)
    (define scheme+-names
      (apply append (map import-set-names (filter scheme+-set? (apply append (map cdr (filter import? forms)))))))
    (define (rewrite-set s)
      (if (scheme+-set? s)
	  s
	  (let ((excluded (filter (lambda (n) (let ((p (assq (car n) scheme+-names))) (and p (not (equal? p n))))) (import-set-names s))))
	    (cond ((null? excluded) s)
		  ((eq? (car s) 'except) (append s (map car excluded)))
		  (else `(except ,s ,@(map car excluded)))))))
    (map (lambda (f)
	   (cond ((import? f) `(import ,@(map rewrite-set (cdr f))))
		 ((and (list? f) (pair? f) (eq? (car f) 'define-library) (pair? (cdr f)))
		  `(define-library ,(cadr f) ,@(rewritten (cddr f))))
		 (else f)))
	 forms))
  (rewritten forms))


;; The compiler of MIT Scheme writes car , + , vector-ref , flo:+ ... in the machine code only in a file that has the declaration
;; usual-integrations ; else each one is a call (a loop on integers : 3.5 times slower). The declaration supposes that these
;; names are the ones of MIT Scheme. Here each name of the program is followed through its imports , and the names that are
;; not the ones of MIT Scheme are excluded : (mit-declare (usual-integrations fx+ ...)) ; they are :
;;   - the names that the program defines or assigns , an overloaded operator for example ;
;;   - the names that another library gives with another value (fx+ of Scheme+) ;
;;   - the names that no known import gives : they come from a library of the user , that the converter has not read.
;; declare is the one of Scheme+ : the one of MIT Scheme is imported under the name mit-declare.
;; A file without import is not changed.

(define (with-usual-integrations forms)
  (define (head? f h) (and (list? f) (pair? f) (eq? (car f) h)))
  (define import-declare '(rename (only (mit legacy runtime) declare) (declare mit-declare)))
  (define (declaration imports body)
    `(mit-declare (usual-integrations ,@(names-not-integrated (apply append (map cdr imports)) body))))
  (define (library f)
    (let* ((clauses (cddr f)) (imports (filter (lambda (c) (head? c 'import)) clauses)))
      (if (or (null? imports) (not (memq 'begin (map (lambda (c) (and (pair? c) (car c))) clauses))))
	  f
	  `(define-library ,(cadr f)
	     ,@(let loop ((clauses clauses))
		 (if (head? (car clauses) 'begin)
		     `((import ,import-declare)
		       (begin ,(declaration imports clauses) ,@(cdr (car clauses)))
		       ,@(cdr clauses))
		     (cons (car clauses) (loop (cdr clauses)))))))))
  (let loop ((forms forms) (before '()) (imports '())) ; the libraries , the imports of the program , the program
    (cond ((and (pair? forms) (head? (car forms) 'define-library) (pair? (cdr (car forms))))
	   (loop (cdr forms) (cons (library (car forms)) before) imports))
	  ((and (pair? forms) (head? (car forms) 'import))
	   (loop (cdr forms) (cons (car forms) before) (cons (car forms) imports)))
	  ((or (null? forms) (null? imports)) (append (reverse before) forms))
	  (else (append (reverse before) (list `(import ,import-declare) (declaration imports forms)) forms)))))

;; the names that usual-integrations declares , in a table
(define (names-of-usual-integrations)
  (define table (make-hash-table))
  (load-option 'sf)
  (let ((optimizer (->environment '(scode-optimizer expansion))))
    (for-each (lambda (list) (for-each (lambda (n) (hash-set! table n #t)) (environment-lookup optimizer list)))
	      '(usual-integrations/expansion-names usual-integrations/constant-names)))
  table)

;; is the target x of an assignment the element of a container ? ($bracket-apply$ v i) , and with the type annotation
;; ($bracket-apply-vector-natural$ v i) ...
(define (element-target? x)
  (and (pair? x) (symbol? (car x)) (string-prefix? "$bracket-apply" (symbol->string (car x)))))

;; the names of usual-integrations written in the code , that are not the variables of MIT Scheme here
(define (names-not-integrated import-sets body)
  (define integrated-names (names-of-usual-integrations))
  (define table (make-hash-table)) ; name -> #t : integrated , #f : not
  (define names '())
  (define (exclude! x) (when (symbol? x) (hash-set! table x #f)))
  (define (exclude-all! x) (cond ((pair? x) (exclude-all! (car x)) (exclude-all! (cdr x))) (else (exclude! x))))
  (define (exclude-targets! l) ; a name , or (a b ...) for several values ; not ($bracket-apply$ v i) : an element
    (for-each (lambda (x) (unless (element-target? x) (exclude-all! x))) l))
  (for-each (lambda (s)
	      (for-each (lambda (n) ; (name library . name-in-the-library)
			  (hash-set! table (car n) (and (equal? (cadr n) '(mit legacy runtime)) (eq? (car n) (cddr n)))))
			(import-set-names s)))
	    import-sets)
  (let definitions ((x body))
    (when (and (pair? x) (not (memq (car x) '(quote quasiquote))))
      (when (and (symbol? (car x)) (list? x) (pair? (cdr x)))
	(let ((head (symbol->string (car x))))
	  (cond ((eq? (car x) 'define-syntax) #f) ; a macro : never integrated , and refused in the declaration
		((memq (car x) '(define-values define-record-type)) (exclude-all! (cdr x)))
		((or (string-prefix? "def" head) (string-prefix? "overload" head)) ; define , def , define-overload-operator ...
		 (exclude! (let name ((x (cadr x))) (if (pair? x) (name (car x)) x)))
		 (when (memq (car x) '(defvar define-integrable)) (exclude-all! (cadr x))))
		((eq? (car x) 'declare) (exclude-all! (cdr x)))
		((memq (car x) '(set! <+ ⥆ :+ <- ← := :=>)) (exclude-targets! (cdr (reverse (cdr x))))) ; the last one is the value
		((memq (car x) '(+> ⥅ |+:| -> → |=:|)) (exclude-targets! (cddr x))))))
      (definitions (car x))
      (definitions (cdr x))))
  (let note ((x body))
    (cond ((and (pair? x) (eq? (car x) 'quote)) #f)
	  ((pair? x) (note (car x)) (note (cdr x)))
	  ((and (symbol? x) (not (hash-ref table x #f))) ; excluded , or unknown
	   (hash-set! table x #t) ; noted once
	   (when (hash-ref integrated-names x #f)
	     (set! names (cons x names))))))
  (reverse names))

;; In Guile <- and := only assign (in Racket they define a name not yet bound) : an assignment to a name that is
;; defined nowhere in the program (nor in Guile , nor in Scheme+) is reported on stderr , the definition is written
;; with <+ (or define , declare). The test is made on the whole file : a name bound anywhere in it (definition ,
;; parameter , variable of a let or a do ...) is accepted , and a variable of an imported module of the program can not be
;; known : it is a warning , the conversion is made.

(define assignment-operators-first '(<- ← := :=> <v ⇜)) ; (<- target ... expr)
(define assignment-operators-last '(-> → |=:| v> ⇝)) ; (-> expr target ...)

(define (formals->names f) ; the names of formal parameters , with #:optional #:key #:rest and (name default)
  (cond ((symbol? f) (list f))
	((pair? f) (append (formals->names (car f)) (formals->names (cdr f))))
	(else '())))

(define (bound-names forms)
  (define names (make-hash-table))
  (define (add! l) (for-each (lambda (n) (when (symbol? n) (hash-set! names n #t))) l))
  (define (bindings->names bs) ; ((x e) ...) or (((a b) e) ...)
    (if (list? bs)
	(apply append (map (lambda (b) (if (pair? b) (formals->names (car b)) (formals->names b))) bs))
	'()))
  (let walk ((x forms))
    (when (pair? x)
      (let ((head (car x)) (args (cdr x)))
	(when (and (symbol? head) (pair? args))
	  (case head
	    ((define define* define-values define-syntax define-public define-macro def defvar <+ ⥆ :+ declare
	      define-syntax-rule define-record-type define-inline)
	     (add! (formals->names (if (memq head '(declare)) args (car args)))))
	    ((+> |+:| ⥅) (add! (formals->names (cdr args))))
	    ((lambda lambda* λ lambda+ case-lambda)
	     (if (eq? head 'case-lambda)
		 (for-each (lambda (c) (when (pair? c) (add! (formals->names (car c))))) args)
		 (add! (formals->names (car args)))))
	    ((let let* letrec letrec* let-values let*-values letrec-values do)
	     (if (symbol? (car args)) ; named let
		 (begin (add! (list (car args)))
			(when (pair? (cdr args)) (add! (bindings->names (cadr args)))))
		 (add! (bindings->names (car args)))))
	    (else #f))))
      (walk (car x))
      (walk (cdr x))))
  names)

;; the names of the libraries of R7RS , of (srfi 1) and of (Scheme+) , in a table made at the first call
(define known-names #f)

(define known-libraries
  '((scheme base) (scheme case-lambda) (scheme char) (scheme complex) (scheme cxr) (scheme eval) (scheme file)
    (scheme inexact) (scheme lazy) (scheme process-context) (scheme read) (scheme write) (srfi 1) (|Scheme+|)))

(define (known-binding? name)
  (unless known-names
    (set! known-names (make-hash-table))
    (for-each (lambda (lib) (for-each (lambda (n) (hash-set! known-names (car n) #t)) (import-set-names lib)))
	      known-libraries))
  (hash-ref known-names name #f))

(define (check-assignments forms parser)
  (define names (bound-names forms))
  (define reported (make-hash-table))
  (define (check! target form)
    (for-each (lambda (n)
		(when (and (symbol? n)
			   (not (hash-ref names n #f))
			   (not (known-binding? n))
			   (not (hash-ref reported n #f)))
		  (hash-set! reported n #t)
		  (display parser stderr)
		  (display " : warning : " stderr)
		  (write n stderr)
		  (display " is assigned but defined nowhere in the program , in : " stderr)
		  (write form stderr) (newline stderr)
		  (display "  (in MIT Scheme <- and := only assign : define it with <+ , define or declare)" stderr)
		  (newline stderr)))
	      (cond ((symbol? target) (list target))
		    ((and (list? target) (pair? target) (not (element-target? target))
			  (and-map symbol? target))
		     target) ; (a b ...) of values
		    (else '()))))
  (parameterize ((param:reader-fold-case? #f)) ; the names are written as in the program : M , and not |M|
  (let walk ((x forms))
    (when (pair? x)
      (when (and (symbol? (car x)) (list? x) (>= (length x) 3))
	(cond ((memq (car x) assignment-operators-first)
	       (for-each (lambda (t) (check! t x)) (reverse (cdr (reverse (cdr x))))))
	      ((memq (car x) assignment-operators-last)
	       (for-each (lambda (t) (check! t x)) (cddr x)))))
      (unless (memq (car x) '(quote quasiquote syntax quasisyntax))
	(walk (car x))
	(walk (cdr x)))))))


;; the header of the file : spaces and comments , a shebang (#!...guile... !#) kept in the output , the directives
;; #!curly-infix , #lang reader SRFI-105 (or SRFI-110) , #reader SRFI-105 (or SRFI-110) (a file written for Racket)
;; skipped (as by curly-infix2prefix4racket.rkt of SRFI 105 and of SRFI 110 : at the beginning of the file ,
;; #!curly-infix does not change the reading of the sweet-expressions) , #!r6rs.
;; Returns two values : the text after the header , and #t when the directive #!r6rs has been read.
(define (skip-header text)
  (define header-line
    (make-regexp (string-append "^([[:space:]]+|;[^\n]*\n"
				"|#!curly-infix[[:blank:]]*\n"
				"|#lang reader SRFI-1(05|10)[^\n]*\n"
				"|#reader SRFI-1(05|10)[^\n]*\n)")))
  (define r6rs (make-regexp "^#!r6rs[[:blank:]]*\n"))
  (define racket-shebang (make-regexp "^#![^\n]*racket[^\n]*\n"))
  (define directive (make-regexp "^#!(curly-infix|sweet|no-sweet|fold-case|no-fold-case)[[:blank:]\n;]"))
  (let loop ((t text) (r6rs? #f))
    (cond ((regexp-exec header-line t)
	   => (lambda (m) (loop (substring t (match:end m 0)) r6rs?)))
	  ((regexp-exec racket-shebang t) ; a file written for Racket : the line is kept as a comment
	   => (lambda (m)
		(display ";; " stdout)
		(display (match:substring m 0) stdout)
		(loop (substring t (match:end m 0)) r6rs?)))
	  ((and (string-prefix? "#!" t) ; the first line of a script (#!/...) : MIT Scheme can not read it , it is kept as a comment
		(not (regexp-exec directive t))
		(not (string-prefix? "#!r6rs" t)))
	   (let ((end (or (string-index t #\newline) (- (string-length t) 1))))
	     (display ";; " stdout)
	     (display (substring t 0 (+ end 1)) stdout)
	     (loop (substring t (+ end 1)) r6rs?)))
	  ((regexp-exec r6rs t)
	   => (lambda (m)
		(display "Detected R6RS code: #!r6rs" stderr) (newline stderr) (newline stderr)
		(loop (substring t (match:end m 0)) #t)))
	  (else (values t r6rs?)))))


(define (count-lines s)
  (let loop ((i 0) (n 0))
    (cond ((= i (string-length s)) n)
	  ((char=? (string-ref s i) #\newline) (loop (+ i 1) (+ n 1)))
	  (else (loop (+ i 1) n)))))

  ) ; end begin
) ; end library
