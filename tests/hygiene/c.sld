(define-library (hygiene c) (import (scheme base) (hygiene b)) (export triple) (begin (define-syntax triple (syntax-rules () ((_ e) (let ((x e)) (list x (scale x 1) (add x 1))))))))
