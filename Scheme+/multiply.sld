;; Translated from Scheme+ for CHICKEN (multiply.scm) for MIT Scheme.
;; Translated from Scheme+ for Racket (multiply.rkt) for Guile.

(define-library (Scheme+ multiply)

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
	·
	×)

  (begin

(mit-declare (usual-integrations
    fxquotient fxremainder))



   ; alt gr + ; 

  (define · *)
  (define × *)





 ; end library

  ) ; end begin
) ; end library
