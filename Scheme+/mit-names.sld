;; mit-names.sld
;; MIT Scheme version (MIT/GNU Scheme 12.1)
;; The modules of Scheme+ for MIT Scheme are translated from Scheme+ for CHICKEN. This library gives them the names of CHICKEN
;; and of SRFI 13 that they use and that MIT Scheme does not have , or has with another meaning. They are imported one by one ;
;; the forms and procedures of Racket and Guile are in mit-compat.sld.
;;
;; - ir-macro-transformer and strip-syntax : MIT Scheme has er-macro-transformer only ;
;; - fx+ , fx< ... : on the integer operations int:+ , int:< ... , that check their arguments. The fx+ of MIT Scheme checks
;;   nothing : (fx+ 1 2.) gives 49090641. A result too large for a fixnum is an exact integer , not an error ;
;; - format , fprintf : written here (the format of MIT Scheme must be loaded) : ~a ~s ~v ~% ~n ~~ ;
;; - string->keyword : MIT Scheme has no keyword that can be read back : the symbol name: .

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



(define-library (Scheme+ mit-names)

  (import (except (scheme base) read-string)
	  (rename (only (scheme base) read-string) (read-string base-read-string))
	  (scheme char)
	  (scheme write)
	  (only (mit legacy runtime)
		er-macro-transformer identifier? identifier->symbol generate-uninterned-symbol
		make-key-weak-eqv-hash-table hash-table-ref/default hash-table-set!
		condition? condition/report-string
		flo:flonum? int:+ int:- int:* int:< int:<= int:= int:> int:>= bitwise-not
		pp))

  (export add1 sub1 flonum?
	  fx+ fx- fx* fx< fx<= fx= fx> fx>= fxmax fxmin fxnot
	  format fprintf
	  gensym void
	  handle-exceptions print-error-message
	  ir-macro-transformer ir->er strip-syntax
	  read-string pretty-print with-output-to-string
	  string->keyword string-contains string-contains-ci string-index string-index-right)

  (begin

;; ---------- the macros of CHICKEN

;; (ir-macro-transformer (lambda (form inject compare) ...)) : the identifiers of the form are given renamed (here by a marker ,
;; an uninterned symbol) ; in the result a marker is the identifier of the user , any other symbol a name of the library of
;; the macro , (inject symbol) a name of the user
(define identifiers (make-key-weak-eqv-hash-table)) ; marker -> the identifier of the user (a symbol or a syntactic closure)
(define (identifier-of marker) (hash-table-ref/default identifiers marker #f))

(define (map-identifiers f x)
  (cond ((pair? x) (cons (map-identifiers f (car x)) (map-identifiers f (cdr x))))
	((vector? x) (vector-map (lambda (e) (map-identifiers f e)) x))
	((identifier? x) (f x))
	(else x)))

;; the datum , the renamed identifiers back to their names
(define (strip-syntax x)
  (map-identifiers (lambda (id) (identifier->symbol (or (identifier-of id) id))) x))

(define (ir->er transformer)
  (lambda (form rename compare)
    (let ((markers '())) ; identifier -> marker
      (define (mark id)
	(let ((known (assq id markers)))
	  (if known
	      (cdr known)
	      (let ((marker (generate-uninterned-symbol)))
		(hash-table-set! identifiers marker id)
		(set! markers (cons (cons id marker) markers))
		marker))))
      (define (unmark id) (or (identifier-of id) (if (symbol? id) (rename id) id)))
      (map-identifiers unmark
		       (transformer (map-identifiers mark form)
				    (lambda (id) (if (identifier-of id) id (mark id)))
				    (lambda (a b) (and (identifier? a) (identifier? b) (compare (unmark a) (unmark b)))))))))

(define-syntax ir-macro-transformer
  (syntax-rules ()
    ((_ transformer) (er-macro-transformer (ir->er transformer)))))

(define (gensym . prefix) (generate-uninterned-symbol))


;; ---------- numbers

(define (add1 x) (+ x 1))
(define (sub1 x) (- x 1))
(define (flonum? x) (flo:flonum? x))

(define fx+ int:+)
(define fx- int:-)
(define fx* int:*)
(define fx< int:<)
(define fx<= int:<=)
(define fx= int:=)
(define fx> int:>)
(define fx>= int:>=)
(define (fxmax a b) (if (int:< a b) b a))
(define (fxmin a b) (if (int:< a b) a b))
(define fxnot bitwise-not)


;; ---------- output

(define (void . ignored) (if #f #f))

(define (write-format port control args)
  (let ((n (string-length control)))
    (let loop ((i 0) (args args))
      (cond ((>= i n) (if (pair? args) (error "format: too many arguments" control args)))
	    ((and (char=? (string-ref control i) #\~) (< (+ i 1) n))
	     (let ((directive (string-ref control (+ i 1))))
	       (case directive
		 ((#\a #\A #\s #\S #\v #\V)
		  (if (null? args) (error "format: too few arguments" control))
		  (if (memv directive '(#\a #\A)) (display (car args) port) (write (car args) port))
		  (loop (+ i 2) (cdr args)))
		 ((#\% #\n #\N) (newline port) (loop (+ i 2) args))
		 ((#\~) (write-char #\~ port) (loop (+ i 2) args))
		 (else (error "format: unknown directive" directive control)))))
	    (else (write-char (string-ref control i) port) (loop (+ i 1) args))))))

;; (format control arg ...) and (format #f control arg ...) give a string , (format port control arg ...) writes on the port ,
;; #t : the current output port
(define (format destination . args)
  (define (to-string control args)
    (let ((port (open-output-string))) (write-format port control args) (get-output-string port)))
  (cond ((string? destination) (to-string destination args))
	((not destination) (to-string (car args) (cdr args)))
	(else (write-format (if (eq? destination #t) (current-output-port) destination) (car args) (cdr args)))))
(define (fprintf port control . args) (write-format port control args))

;; the form x as code on several lines
(define (pretty-print x . port) (pp x (if (pair? port) (car port) (current-output-port)) #t))


;; ---------- exceptions

(define-syntax handle-exceptions
  (syntax-rules ()
    ((_ e handler body ...) (guard (e (#t handler)) body ...))))

(define (print-error-message e . port)
  (let ((port (if (pair? port) (car port) (current-output-port))))
    (display "Error: " port)
    (if (condition? e) (display (condition/report-string e) port) (write e port))
    (newline port)))


;; ---------- ports

;; what the procedure thunk writes on the current output port
(define (with-output-to-string thunk)
  (let ((port (open-output-string)))
    (parameterize ((current-output-port port)) (thunk))
    (get-output-string port)))

;; (read-string k [port]) ; CHICKEN : (read-string #f port) reads up to the end of the file
(define (read-string k . port)
  (let ((port (if (pair? port) (car port) (current-input-port))))
    (if k
	(base-read-string k port)
	(let loop ((parts '()))
	  (let ((s (base-read-string 4096 port)))
	    (if (eof-object? s) (apply string-append (reverse parts)) (loop (cons s parts))))))))


;; ---------- strings and symbols

(define (string->keyword s) (string->symbol (string-append s ":")))

(define (char-test criterion) (if (procedure? criterion) criterion (lambda (c) (char=? c criterion))))

;; the index of the first (the last) character equal to a character , or that satisfies a predicate ; #f if none
(define (string-index s criterion)
  (let ((ok? (char-test criterion)) (n (string-length s)))
    (let loop ((i 0)) (cond ((>= i n) #f) ((ok? (string-ref s i)) i) (else (loop (+ i 1)))))))
(define (string-index-right s criterion)
  (let ((ok? (char-test criterion)))
    (let loop ((i (- (string-length s) 1))) (cond ((< i 0) #f) ((ok? (string-ref s i)) i) (else (loop (- i 1)))))))

;; the index of the first occurrence of the string pattern in the string s , #f if none
(define (string-contains s pattern)
  (let* ((n (string-length s)) (m (string-length pattern)) (last (- n m)))
    (let loop ((i 0))
      (cond ((> i last) #f)
	    ((let same ((j 0)) (or (= j m) (and (char=? (string-ref s (+ i j)) (string-ref pattern j)) (same (+ j 1))))) i)
	    (else (loop (+ i 1)))))))
(define (string-contains-ci s pattern) (string-contains (string-foldcase s) (string-foldcase pattern)))

  ) ; end begin
) ; end library
