;; sweet-infix2prefix4mit.scm

;; The parser of Scheme+ for MIT Scheme for the programs written in sweet-expressions (SRFI 110 : the indentation gives the
;; parenthesis , with the curly infix , the neoteric expressions and all of Scheme+ : infix with precedence , [ ] ,
;; superscripts , postfix , pragmas , type annotations). The code written with parenthesis gives the same forms as with
;; curly-infix2prefix4mit.scm. It writes the program in prefix Scheme on the standard output.
;; As specified by SRFI 110 , a parsing directive written alone at the beginning of a line (not at the beginning of the
;; file) changes the reading from the next datum : #!curly-infix reads the rest of the file with the rules of SRFI 105 ,
;; #!sweet goes back to the sweet-expressions , #!no-sweet reads with the read of MIT Scheme.
;; An empty line ends an expression.

;; usage : sweet-infix2prefix4mit [--verbose] program-sweet+.scm > program.scm
;; (the script sweet-infix2prefix4mit runs this program , compiled by make)

;; Translated from sweet-infix2prefix4chicken.scm (Scheme+ for CHICKEN) for MIT Scheme , as curly-infix2prefix4mit.scm.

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


(import
	(scheme base)
	(scheme write)
	(scheme file)
	(SRFI-110 kernel)
	(only (SRFI-105 annot+) remove-annotation-markers)
	(SRFI-105 parser-common)
	(only (Scheme+ parser-declarations) verify-if-declaration-for-parser-then-store-it reset-declarations-for-parser!)
	(only (Scheme+ care-of-quotes) process-care-of-quotes)
	(SRFI-105 mit-writer)
	(only (mit legacy runtime)
	      command-line-arguments exit string-prefix?)
	(only (Scheme+ mit-names)
	      handle-exceptions print-error-message)
	(rename (only (Scheme+ mit-names) read-string) (read-string read-whole-string))
	(rename (only (mit legacy runtime) declare) (declare mit-declare)))

(mit-declare (usual-integrations))


(define version "3.4") ; the version of SRFI 110 for Racket that this parser follows
(define scheme+-version "23.0")

(define stderr (current-error-port))
(define stdout (current-output-port))

(define verbose #f)


;; the forms of the file , without the pragmas of the top level (dropped , they act on the rest of the file)
(define (read-forms in src)
  (let loop ((acc '()))
    ;; the directives #!curly-infix , #!sweet , #!no-sweet of SRFI 110 change the reader of the file from the next datum
    (define result (read-with-directives in src))
    (cond ((eof-object? result) (reverse acc))
	  ((begin
	     (process-annotation-pragma result) ; ANNOTATION-ON / ANNOTATION-OFF : stay in the code as markers of region
	     (or (process-strict-pragma result) ; BEGIN-STRICT-SRFI-105-REGION / END-STRICT-SRFI-105-REGION
		 (verify-if-declaration-for-parser-then-store-it result))) ; a declaration of postfix operators
	   (loop acc))
	  (else (loop (cons result acc))))))


(define (convert-file src)
  (set-annot-flag! #f) ; the pragmas act only on the file where they are written
  (set-annot-on-read! #f)
  (reset-srfi-strict!)
  (reset-declarations-for-parser!)
  (enable-sweet) ; SRFI 110 : a file starts in the indentation (sweet-expression) mode
  (when verbose
    (display (string-append "SRFI 110 Curly Infix , Neoteric and Sweet expressions v" version " for Scheme+ v"
			    scheme+-version " (MIT Scheme) by Damien Mattei.")
	     stderr)
    (newline stderr)
    (display "(based on code from David A. Wheeler and Alan Manuel K. Gloria.)" stderr) (newline stderr) (newline stderr))
  (let*-values (((text) (call-with-input-file src (lambda (port) (read-whole-string #f port))))
		((code flag-r6rs) (skip-header text))
		;; the lines of the header , skipped , are given back as empty lines (MIT Scheme can not set the line of
		;; a port) ; the port can give back characters (the reader of SRFI 110 looks ahead at the directives)
		((in) (open-input-string-with-unread
		       (string-append (make-string (count-lines (substring text 0 (- (string-length text) (string-length code))))
						   #\newline)
				      code))))
    (if flag-r6rs
	(let ((result (read-with-directives in src)))
	  (when (eof-object? result)
	    (error "ERROR: EOF : End Of File : " result))
	  (display ";; #!r6rs") (newline) ; R6RS code : the line is kept as a comment , MIT Scheme does not read #!r6rs
	  (write-form (remove-annotation-markers result) stdout)
	  (newline))
	(let ((result (read-forms in src)))
	  (when (null? result)
	    (error "ERROR: Empty program."))
	  (when verbose
	    (display (if (get-annot-on-read) "type annotation : on" "type annotation : off") stderr) (newline stderr))
	  ;; the type annotation when a pragma ANNOTATION-ON has been read in the file
	  (let ((converted (annotate-or-remove-types (process-care-of-quotes result) (get-annot-on-read))))
	    (check-assignments converted "sweet-infix2prefix4mit")
	    (for-each (lambda (expr) (write-form expr stdout))
		      converted))))))


(define (main options)
  (when (member "--help" options)
    (display "sweet-infix2prefix4mit documentation:") (newline) (newline)
    (display "sweet-infix2prefix4mit [options] file2parse.scm") (newline)
    (newline)
    (display "options:") (newline) (newline)
    (display "  --verbose : display information on stderr") (newline) (newline)
    (exit 0))
  (when (member "--verbose" options)
    (set! verbose #t))
  (when (null? options)
    (display "sweet-infix2prefix4mit : a file name is needed (see --help)" stderr) (newline stderr)
    (exit 1))
  (let ((file-name (car (reverse options))))
    (when (string-prefix? "--" file-name)
      (error "filename start with -- ,this is confusing with options."))
    ;; an error (of reading , of parsing) : its message only , without the prompt of MIT Scheme
    (handle-exceptions e
	(begin (print-error-message e stderr) (exit 1))
      (convert-file file-name))))

(main (command-line-arguments))
(exit 0)
