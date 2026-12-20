;; build.scm : compiles the libraries of Scheme+ , called by the Makefile from the directory of the repository :
;;   mit-scheme --quiet --no-init-file --load mit/build.scm -- Scheme+/mit-names.sld Scheme+/mit-compat.sld ... < /dev/null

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

;; The files are given in the order of their dependencies. Scheme+/x.sld gives lib/Scheme+/x.comld (the compiled library) and
;; lib/Scheme+/x.bcild (the names of its procedures , for the messages) ; build/Scheme+/x.binld is intermediate. A library is
;; compiled when its source has changed , or a library that it imports , or a file of mit/. The process ends with an error at the
;; first library that can not be compiled. The standard output has one line per library ; the messages of the compiler go to
;; build/build.log. A program (x.scm , that starts with its imports) gives lib/x.com.
;;
;; lib/ has only the compiled libraries : find-scheme-libraries! of MIT Scheme 12.1 fails on a directory of more than 128 files
;; (.sld , .binld , .comld).

(define (load-here name) (load (merge-pathnames name (directory-pathname (current-load-pathname)))))
(load-here "compile.scm")
(load-here "hygiene")

(define console (current-output-port))
(define (say . l) (for-each (lambda (x) (display x console)) l) (newline console) (flush-output console))

;; Scheme+/x.sld -> directory/Scheme+/x.extension
(define (output directory file extension)
  (string-append directory "/" (string-head file (- (string-length file) 3)) extension))

(define (program? file) (string-suffix? ".scm" file))
(define (compiled-file file) (output "lib" file (if (program? file) "com" "comld")))

(define (newer? a b) (> (file-modification-time a) (file-modification-time b)))

;; the name of the library (#f for a program) and the names of the libraries it imports (L for (only L x) , (rename (only L x) (x y)) ...)
(define (name-and-imports file)
  (let* ((form (parameterize ((param:reader-fold-case? #f)) (call-with-input-file file read)))
	 (sets (append-map cdr (filter (lambda (x) (and (pair? x) (eq? (car x) 'import))) (if (program? file) (list form) (cddr form))))))
    (cons (if (program? file) #f (cadr form))
	  (map (lambda (set)
		 (let loop ((set set))
		   (if (and (memq (car set) '(only except prefix rename)) (pair? (cdr set)) (pair? (cadr set)))
		       (loop (cadr set))
		       set)))
	       sets))))

(define to-compile '()) ; names of libraries

(define (needed? file)
  (let ((compiled (compiled-file file)) (names (name-and-imports file)))
    (and (or (not (file-exists? compiled))
	     (any (lambda (f) (newer? f compiled)) (list file "mit/hygiene.scm" "mit/compile.scm" "mit/build.scm"))
	     (any (lambda (name) (member name to-compile)) (cdr names)))
	 (begin
	   (set! to-compile (cons (car names) to-compile))
	   #t))))

(define (build files)
  (call-with-output-file "build/build.log"
    (lambda (log)
      (parameterize ((notification-output-port log) (trace-output-port log) (current-output-port log))
	(let ((files (filter needed? files)))
	  (find-scheme-libraries! "lib/")
	  (for-each
	   (lambda (file)
	     (say "COMPILING " file)
	     (with-exception-handler
	      (lambda (e)
		(if (condition? e)
		    (begin
		      (say "ERROR : " file " : " (condition/report-string e))
		      (exit 1))
		    (raise-continuable e)))
	      (lambda ()
		(compile-r7rs file (output "build" file (if (program? file) "bin" "binld")) (compiled-file file))
		(if (not (program? file))
		    (find-scheme-libraries! (compiled-file file)))))) ; the next libraries use it
	   files)))))
  (exit 0))

(build (command-line-arguments))
