;; Translated from Scheme+ for CHICKEN (modulo.scm) for MIT Scheme.
;; Translated from Scheme+ for Racket (modulo.rkt) for Guile.



(define-library (Scheme+ modulo)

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
	%
	orig-%)

  (begin

(mit-declare (usual-integrations
    fxquotient fxremainder))



  


  (define % modulo)
  (define orig-% modulo)
  




 ;  end library

  ) ; end begin
) ; end library
