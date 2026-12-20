;; Translated from Scheme+ for CHICKEN (square-and-cubic-root.scm) for MIT Scheme.
;; Translated from Scheme+ for Racket (square-and-cubic-root.rkt) for Guile.

(define-library (Scheme+ square-and-cubic-root)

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
	√
	∛)

  (begin

(mit-declare (usual-integrations
    fxquotient fxremainder))



  


  ;; (√ 2)
  ;; 1.4142135623730951
  (define √ sqrt)

  ;; (∛ 7)
  ;; 1.912931182772389
  (define ∛ (lambda (x) (expt x (/ 1 3))))

  ) ; end begin
) ; end library
