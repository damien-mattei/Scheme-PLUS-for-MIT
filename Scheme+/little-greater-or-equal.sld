;; Translated from Scheme+ for CHICKEN (little-greater-or-equal.scm) for MIT Scheme.
;; Translated from Scheme+ for Racket (little-greater-or-equal.rkt) for Guile.



(define-library (Scheme+ little-greater-or-equal)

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
	≤
	≥)

  (begin

(mit-declare (usual-integrations
    fxquotient fxremainder))



  

  ;; {3 ≤ 4}
  ;; #t

  ;; {3 ≤ 4 ≤ 5}
  ;; #t
  (define ≤ <=)

  (define ≥ >=)

  ) ; end begin
) ; end library
