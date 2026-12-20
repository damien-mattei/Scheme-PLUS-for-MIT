;; Translated from Scheme+ for CHICKEN (overload.scm) for MIT Scheme.
;; The procedures used by the macros of (Scheme+ overload) at expansion time.

(define-library (Scheme+ overload-for-syntax)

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
	(Scheme+ syntax-case)
	(only (srfi 1)
	      every)
	(only (mit legacy runtime)
	      ->environment environment-lookup environment-bound? environment-reference-type exact-integer?
	      make-key-weak-eqv-hash-table hash-table-set! hash-table-ref/default)
	(rename (only (mit legacy runtime) declare) (declare mit-declare)))

  (export
	already-overloaded? current-expression definition-expansion exported-binding find-library
	imported-binding module-name? note-overloaded! operator-overload-kind overload-expansion)

  (begin

(mit-declare (usual-integrations
    fxquotient fxremainder))


  ;; MIT Scheme : the code being expanded (a program , a library , the REPL) has one syntactic environment , and the environment
  ;; of its imports. A name that the program imports and overloads is one variable of the program , that starts with the imported
  ;; value (hygiene.scm) : the procedure to overload is then the name itself.
  (define syntax-package (->environment '(runtime syntax top-level)))
  (define (current-senv) ((environment-lookup syntax-package 'top-level-senv)))
  (define senv->runtime (environment-lookup (->environment '(runtime syntax environment)) 'senv->runtime))

  ;; the names already overloaded in each module (or at the top level) , at expansion time : the next overloads of a
  ;; name refer to the overloaded procedure already defined
  (define overloaded-in-modules (make-key-weak-eqv-hash-table)) ; syntactic environment -> list of names

  (define (note-overloaded! id)
    (let ((senv (current-senv)))
      (hash-table-set! overloaded-in-modules senv
		       (cons (syntax->datum id) (hash-table-ref/default overloaded-in-modules senv '())))))

  (define (already-overloaded? id)
    (and (memq (syntax->datum id) (hash-table-ref/default overloaded-in-modules (current-senv) '())) #t))

  ;; the library of a library name ((scheme base) , (srfi 1)) , or #f
  (define database (->environment '(runtime library database)))
  (define registered-library? (environment-lookup database 'registered-library?))
  (define (find-library d) (registered-library? d (current-library-db)))
  (define (current-library-db) ((environment-lookup database 'current-library-db)))

  ;; in (overload-operator proc x funct (pred ...)) , is x a library name rather than the list of return values ?
  ;; a library name is a list of symbols naming an existing library , as (scheme base) or (srfi 1)
  (define (module-name? stx)
    (let ((d (syntax->datum stx)))
      (and (pair? d)
	   (list? d)
	   (every (lambda (x) (or (symbol? x) (exact-integer? x))) d)
	   (find-library d)
	   #t)))

  ;; is the value sym exported by the library named d ?
  (define (exported-binding d sym)
    (and (find-library d)
	 (call-with-current-continuation
	  (lambda (k)
	    (with-exception-handler
	     (lambda (e) (k #f))
	     (lambda () (eq? 'normal (environment-reference-type (environment (list 'only d sym)) sym))))))))

  ;; is the value sym imported in the code being expanded ?
  (define (imported-binding sym)
    (let ((env (senv->runtime (current-senv))))
      (and (environment-bound? env sym) (eq? 'normal (environment-reference-type env sym)))))

  ;; the expression of the current procedure of the name proc-stx : the name itself when it is already overloaded in
  ;; this module (the next overloads add to it , even with a library given) ; the binding of the given library , or
  ;; the imported one , that is also the name itself ; #f for a new name
  (define (current-expression proc-stx module-stx)
    (define sym (syntax->datum proc-stx))
    (cond ((already-overloaded? proc-stx) proc-stx) ; the next overloads add to the overloaded procedure of the module
	  (module-stx (with-syntax ((proc proc-stx) (module module-stx)) (syntax (@ module proc))))
	  ((imported-binding sym) proc-stx)
	  (else (syntax #f))))

  ;; (define proc (overload-add! <current> 'proc kind overload-kind funct (list pred ...)))
  (define (overload-expansion stx proc-stx module-stx kind overload-kind funct-stx preds-stx)
    (syntax-case preds-stx ()
      ((pred ...) #t)
      (_ (syntax-violation 'overload "expected a list of predicates" stx preds-stx)))
    (let ((current (current-expression proc-stx module-stx)))
      (note-overloaded! proc-stx)
      (with-syntax ((proc proc-stx) (current current) (kind (datum->syntax proc-stx kind))
		    (overload-kind (datum->syntax proc-stx overload-kind))
		    (funct funct-stx) ((pred ...) preds-stx))
	(syntax (define proc (overload-add! current 'proc 'kind 'overload-kind funct (list pred ...)))))))

  ;; the kind of an overload of an operator from its predicates : 1 predicate n-ary , 2 predicates binary
  (define (operator-overload-kind stx preds-stx)
    (syntax-case preds-stx ()
      ((pred) 'n-ary)
      ((pred1 pred2) 'exact)
      (_ (syntax-violation 'overload-operator
			   "expected 1 predicate (n-ary overload : all arguments of that type) or 2 predicates (binary overload)"
			   stx preds-stx))))

  ;; (define proc <the overloaded procedure , without overload yet>) : the first step of the old macros
  (define (definition-expansion proc-stx module-stx kind)
    (let ((current (current-expression proc-stx module-stx)))
      (note-overloaded! proc-stx)
      (with-syntax ((proc proc-stx) (current current) (kind (datum->syntax proc-stx kind)))
	(syntax (define proc (overloaded-procedure-of current 'proc 'kind))))))

  ) ; end begin
) ; end library
