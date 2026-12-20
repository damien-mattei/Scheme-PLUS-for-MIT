;; Translated from Scheme+ for CHICKEN (def.scm) for MIT Scheme.
;; Translated from Scheme+ for Racket (def.rkt) for Guile.


;; This file is part of Scheme+

;; Copyright 2021-2025 Damien MATTEI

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





(define-library (Scheme+ def)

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
	(Scheme+ nfx)
	(Scheme+ return)
	(only (Scheme+ return) uses-symbol? escape-syntax)
	(only (Scheme+ mit-names)
	      ir-macro-transformer strip-syntax)
	(rename (only (mit legacy runtime) declare) (declare mit-declare)))

  (export
	def
	return
	return-rec)

  (begin

(mit-declare (usual-integrations
    fxquotient fxremainder))



	

	
	  




;; Welcome to DrRacket, version 8.14 [cs].
;; Language: racket, with debugging; memory limit: 8192 MB.
;; > (require Scheme+/def)
;; > (def (foo) (display "hello") (newline) (return) (display "world") (newline))
;; > (foo)
;; hello
;; > (return)
;; return: can only be used inside def


;; scheme@(guile-user)> (def (foo) (when #t (return "hello") "bye"))
;; scheme@(guile-user)> (foo)
;;  "hello"

;; (def x)

;;(define return '()) ;; for debug of Typed Racket


;;(def (foo) (return 1 2 3))

;; (foo)
;; 1
;; 2
;; 3

;; list of the arguments from the formals of a procedure
;; (formals->list (a b)) -> (cons a (cons b '()))
;; (formals->list (a b . L)) -> (cons a (cons b L))
;; (formals->list L) -> L
(define-syntax formals->list

  (syntax-rules ()

    ((_ ()) '())
    ((_ (a . rest)) (cons a (formals->list rest)))
    ((_ r) r)))


;; the symbol sym is written in the datum d (the body of a def) : the call/cc of return and return-rec are made only
;; when they are used (a return produced by another macro of the body is not seen)
;; uses-symbol? and escape-syntax (of (Scheme+ return)) run at expansion time


;; (def (name . formals) body ...) : without return nor return-rec in the body , a define (no call/cc) ; with return , a
;; call/cc for each call ; with return-rec also , a call/cc for the first call of a recursive procedure.
;; return (and return-rec) are bound by inject on the body (a local macro that calls the continuation) , and given to the
;; return of a template of another macro by the parameter current-return (see return.scm).
(define-syntax def
  (ir-macro-transformer
   (lambda (form inject compare)
     (let ((args (cdr form))
	   (ret (inject 'return))
	   (ret-rec (inject 'return-rec)))
       (cond
	;; (def (var1 ...)) : the variables defined to '()
	((and (pair? args) (pair? (car args)) (null? (cdr args)))
	 `(begin ,@(map (lambda (v) `(define ,v '())) (car args))))
	;; (def (name . formals) body ...)
	((and (pair? args) (pair? (car args)))
	 (let* ((head (car args))
		(name (car head))
		(formals (cdr head))
		(body (cdr args))
		(body-datum (strip-syntax body)))
	   (cond
	    ((not (or (uses-symbol? 'return body-datum)
		      (uses-symbol? 'return-rec body-datum)))
	     `(define ,head ,@body))
	    ((not (uses-symbol? 'return-rec body-datum))
	     `(define ,head
		(call/cc
		 (lambda (ret-id)
		   (parameterize ((current-return ret-id))
		     (let-syntax (,(escape-syntax ret 'ret-id))
		       ,@body))))))
	    (else
	     `(define ,head
		(call/cc
		 (lambda (ret-rec-id)
		   (parameterize ((current-return-rec ret-rec-id))
		     (let-syntax (,(escape-syntax ret-rec 'ret-rec-id))
		       (apply (letrec ((,name (lambda ,formals
						(call/cc
						 (lambda (ret-id)
						   (parameterize ((current-return ret-id))
						     (let-syntax (,(escape-syntax ret 'ret-id))
						       ,@body)))))))
				,name)
			      (formals->list ,formals)))))))))))
	;; (def var)
	((and (pair? args) (null? (cdr args))) `(define ,(car args) '()))
	;; (def var expr expr* ...) : an infix expression
	((pair? args) `(define ,(car args) ($nfx$-rec ,@(cdr args))))
	(else '(error "Bad def form")))))))

 ; end module

  ) ; end begin
) ; end library
