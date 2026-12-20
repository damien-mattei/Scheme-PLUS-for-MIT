;; test-annotation+.scm

;; MIT Scheme version : translated from the tests of Scheme+ for CHICKEN.

;; The final pass of the type annotation in MIT Scheme (SRFI-105/mit-types.sld) : the operations flo:+ , int:+ ... , that test
;; the type of their arguments. A wrong type is an error , as in Racket , interpreted and compiled (not a wrong result , not a
;; crash). To see the code : curly-infix2prefix4mit tests/test-annotation+.scm

;; Copyright 2026 Damien MATTEI

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

ANNOTATION-ON

(import (scheme base)
	(scheme case-lambda)
	(scheme char)
	(scheme cxr)
	(scheme inexact)
	(scheme write)
	(Scheme+)
	(tests rackunit))

;; 1. flonums : (flo:+ ... (flo:* x ...))
(define (horner x)
  (type flonum? x)
  {1.0 + x * {2.0 + x * 3.0}})
(check-equal? (horner 2.0) 17.0)
(check-exn exn:fail:contract? (λ () (horner 2)))     ; an exact integer : an error , as fl* in Racket
(check-exn exn:fail:contract? (λ () (horner "2.0")))

;; 2. fixnums : int:+ , int:* ... (the fix:+ of MIT Scheme never tests its arguments)
(define (next k)
  (type fixnum? k)
  {3 * k + 1})
(check-equal? (next 5) 16)
(check-exn exn:fail:contract? (λ () (next 1.5)))
(check-equal? (next (expt 2 70)) 3541774862152233910273) ; a bignum : exact (an error in Racket)

;; 3. a loop
(define (sum-to n)
  (type fixnum? n)
  (do ((i 0 {i + 1})
       (s 0.0 {s + 0.5}))
      ({i >= n} s)
    (type fixnum? i)
    (type flonum? s)))
(check-equal? (sum-to 4) 2.0)

;; 4. the result of a call in a typed operation : computed once (the order of the arguments is free
;;    in R7RS : from the right in the interpreter of MIT Scheme , not always in the compiled code) , and tested
(<+ calls '())
(define (twice x)
  (type flonum? x)
  (set! calls (cons x calls))
  {x * 2.0})
(type ((flonum?) procedure? (flonum?)) twice) ; the signature of twice : (twice x) is a flonum
(define (sum-of-twice x y)
  (type flonum? x)
  (type flonum? y)
  {(twice x) + (twice y)})
(check-equal? (sum-of-twice 1.0 2.0) 6.0)
(check-equal? (list (length calls) (apply + calls)) '(2 3.0))
(define (wrong x) ; a wrong signature : (wrong x) is an exact integer
  (type flonum? x)
  (exact (round x)))
(type ((flonum?) procedure? (flonum?)) wrong)
(define (sum-of-wrong x)
  (type flonum? x)
  {(wrong x) + 1.0})
(check-exn exn:fail:contract? (λ () (sum-of-wrong 2.0)))

;; 5. a comparison , and the minimum of a flonum and a fixnum (the min of MIT Scheme)
(define (smaller? x y)
  (type flonum? x)
  (type flonum? y)
  {x < y})
(check-equal? (smaller? 1.0 2.0) #t)
(check-exn exn:fail:contract? (λ () (smaller? 1 2.0)))
(define (min-of x i)
  (type flonum? x)
  (type fixnum? i)
  (min x i))
(check-equal? (min-of -0.0 0) (min -0.0 0))

(displayln "test-annotation+ : done")

(tests-report "test-annotation")
