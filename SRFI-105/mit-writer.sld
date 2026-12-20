;; mit-writer.sld

;; MIT Scheme version (MIT/GNU Scheme 12.1)

;; The writer of the converted code , shared by the converters of Scheme+ for MIT Scheme (curly-infix2prefix4mit.scm , SRFI 105 ,
;; and sweet-infix2prefix4mit.scm , SRFI 110) : the pretty printer of MIT Scheme (pp) , that writes a flonum with the fewest
;; digits. It writes 3. and .5 : written here 3.0 and 0.5 , as by the other versions of Scheme+.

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


(define-library (SRFI-105 mit-writer)

  (import
	(scheme base)
	(scheme inexact)
	(scheme write)
	(only (mit legacy runtime)
	      param:reader-fold-case?)
	(only (Scheme+ mit-names)
	      flonum? pretty-print string-contains with-output-to-string)
	(rename (only (mit legacy runtime) declare) (declare mit-declare)))

  (export write-form)

  (begin

(mit-declare (usual-integrations))


    ;; 3. -> 3.0 , -.5 -> -0.5 , 1e-7 is kept
    (define (flonum->text x)
      (let* ((s (number->string x))
	     (sign (if (char=? (string-ref s 0) #\-) "-" ""))
	     (digits (substring s (string-length sign) (string-length s)))
	     (n (string-length digits)))
	(string-append sign
		       (if (char=? (string-ref digits 0) #\.) "0" "")
		       digits
		       (if (char=? (string-ref digits (- n 1)) #\.) "0" ""))))

    ;; the flonums of a form are replaced by symbols , marker + the text of the flonum , then the marker is removed from
    ;; the text written by pretty-print
    (define flonum-marker "SCHEMEPLUSFLONUM")

    (define (mark-flonums x)
      (cond ((and (flonum? x) (finite? x)) (string->symbol (string-append flonum-marker (flonum->text x))))
	    ((pair? x) (cons (mark-flonums (car x)) (mark-flonums (cdr x))))
	    ((vector? x) (vector-map mark-flonums x))
	    (else x)))

    (define (remove-marker s)
      (let ((i (string-contains s flonum-marker)))
	(if i
	    (string-append (substring s 0 i) (remove-marker (substring s (+ i (string-length flonum-marker)))))
	    s)))

    ;; write a form of the converted code on the port
    (define (write-form expr port)
      ;; a program that starts with imports is read with the case of its letters : M , and not |M|
      (parameterize ((param:reader-fold-case? #f))
	(display (remove-marker (with-output-to-string (lambda () (pretty-print (mark-flonums expr)))))
		 port)))

  ) ; end begin
) ; end library
