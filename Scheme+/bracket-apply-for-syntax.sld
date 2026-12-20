;; Translated from Scheme+ for CHICKEN (bracket-apply.scm) for MIT Scheme.
;; The procedures used by the macros of (Scheme+ bracket-apply) at expansion time.

(define-library (Scheme+ bracket-apply-for-syntax)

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
	(Scheme+ parse-square-brackets)
	(Scheme+ for-next-step)
	(Scheme+ array)
	(Scheme+ slice)
	(Scheme+ overload)
	(Scheme+ block)
	(Scheme+ syntax-case)
	(only (Scheme+ mit-names)
	      fx* fx+ fx-)
	(rename (only (mit legacy runtime) declare) (declare mit-declare)))

  (export
	typed-indexes)

  (begin

(mit-declare (usual-integrations
    fx* fx+ fx- fxquotient fxremainder))


  ;; the indexes between [ ] , parsed as by $bracket-apply-vector$ (an infix expression in [ ] : {v[i + 1]})
  (define (typed-indexes arg-brackets)
    (parse-square-brackets-arguments-lister-syntax arg-brackets
                                                   (list (cons '* (syntax fx*))
                                                         (cons '- (syntax fx-))
                                                         (cons '+ (syntax fx+))
                                                         (cons '/ (syntax fxquotient)))))

  ) ; end begin
) ; end library
