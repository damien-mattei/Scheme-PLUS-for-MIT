;; macros that define macros , a vector in a template , a library that imports the + of another library
(define-library (hygiene b)
  (import (except (scheme base) + declare when) (hygiene a))
  (export define-op scale add vec in? private-b define-twice)
  (begin
    (define factor 100)
    (define private-b 'b)
    ;; the macro made has a name of this library (factor) , one of the user (op) and a local variable (x)
    (define-syntax define-op
      (syntax-rules ()
	((_ name op) (define-syntax name (syntax-rules () ((_ a b) (let ((x factor)) (op (* a x) b))) ((_ a) (unless2 #f (op a))))))))
    (define-op scale list)
    (define (add . l) (apply + l))
    (define-syntax vec (syntax-rules () ((_ x) '#(x b (x c)))))
    ;; a variable defined by a macro under a name of its own , at the top level of a program
    (define-syntax define-twice (syntax-rules () ((_ a e) (begin (define tmp e) (define a (list tmp tmp))))))
    (define-twice twice-b 'b)
    (define-syntax in? (syntax-rules (in) ((_ a in b) (list a 'in b)) ((_ a b c) 'no)))))
