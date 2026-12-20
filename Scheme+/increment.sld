;; Translated from Scheme+ for CHICKEN (increment.scm) for MIT Scheme.
;; Translated from Scheme+ for Racket (increment.rkt) for Guile.



(define-library (Scheme+ increment)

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
	(rename (only (mit legacy runtime) declare) (declare mit-declare)))

  (export
	incf
	add1)

  (begin

(mit-declare (usual-integrations
    fxquotient fxremainder))


  
    


;; increment variable
;; this is different than add1 in DrRacket
(define-syntax incf
  (syntax-rules ()
    ((_ x)   (begin (set! x (+ x 1))
		    x))))

(define-syntax add1
  (syntax-rules ()
    ((_ x)   (+ x 1))))




 ; end library

  ) ; end begin
) ; end library
