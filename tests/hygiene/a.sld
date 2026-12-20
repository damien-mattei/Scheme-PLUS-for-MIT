;; a library that defines names that it also imports , and exports them
(define-library (hygiene a)
  (import (scheme base))
  (export declare when + plus3 inc (rename secret-of secret) unless2 count!)
  (begin
    (define-syntax declare (syntax-rules () ((_ a ...) (begin (define a '()) ...))))
    (define-syntax when (syntax-rules () ((_ a ...) (list 'mine a ...))))
    (define (plus3 x) (+ x 3)) ; + before its definition
    (define + (let ((old +)) (lambda l (if (number? (car l)) (apply old l) (cons 'mine l)))))
    (define-syntax inc (syntax-rules () ((_ a) (- a -1)))) ; the standard - , even when the program has another one
    (define private 'private-of-a)
    (define-syntax secret-of (syntax-rules () ((_) private)))
    (define counter 0)
    (define-syntax count! (syntax-rules () ((_) (begin (set! counter (inc counter)) counter))))
    (define-syntax unless2 (syntax-rules () ((_ c e) (if c #f e))))))
