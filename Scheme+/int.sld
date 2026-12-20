;; Translated from Scheme+ for CHICKEN (int.scm) for MIT Scheme.
;; Translated from Scheme+ for Racket (int.rkt) for Guile.

(define-library (Scheme+ int)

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
	int)

  (begin

(mit-declare (usual-integrations
    fxquotient fxremainder))



  


;; (int -3.7)
;; -3
(define (int x)
  (inexact->exact (truncate x)))

  ) ; end begin
) ; end library
