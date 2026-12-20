;; compile.scm : (compile-r7rs "file") compiles a program or a library that imports libraries , in MIT Scheme 12.1
;; usage : mit-scheme --load mit/compile.scm --load mit/hygiene --eval '(find-scheme-libraries! "lib/")' --eval '(compile-r7rs "prog.scm")'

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

;; The compiler (cf) starts with a data base that has only the standard libraries (« Unregistered import libraries ») : it gets
;; here a copy of the current one , without the libraries defined in the file.

(load-option 'sf)
(load-option 'compiler #t)

;; The compiler of MIT Scheme 12.1 never ends on some programs (« Aborting!: out of memory » in its « Side Effect Analysis ») : it
;; joins with append! two lists of variables that share their end , and gets a circular list. This append! does not change them.
;; The other parts of the compiler keep the standard append!.
(let ((analysis (->environment '(compiler fg-optimizer)))
      (others (map ->environment
		   '((compiler fg-optimizer connectivity-analysis) (compiler fg-optimizer subproblem-ordering)))))
  (for-each (lambda (other) (environment-define other 'append! append!)) others)
  (environment-define analysis 'append!
    (lambda (new old)
      (let loop ((new new) (result old))
	(cond ((null? new) result)
	      ((memq (car new) result) (loop (cdr new) result))
	      (else (loop (cdr new) (cons (car new) result))))))))

;; With the declaration usual-integrations , the compiler of MIT Scheme 12.1 computes (+ a b c) as a + (b + c) : with floats
;; the result is not the one of the interpreter , nor of the other Schemes : (* 1e200 1e200 1e-200) gave 1e200 , and +inf.0
;; interpreted. Here + and * are computed from the left , (a + b) + c , as the interpreter does. The interpreter computes
;; (- a b c) as a - (b + c) and (/ a b c) as a / (b * c) : the compiled code gives the same result.
(let* ((optimizer (->environment '(scode-optimizer expansion)))
       (names (environment-lookup optimizer 'usual-integrations/expansion-names))
       (values (environment-lookup optimizer 'usual-integrations/expansion-values))
       (expansion (lambda (name) (cdr (assq name (map cons names values))))))
  (define (three-operands? operands)
    (and (pair? operands) (pair? (cdr operands)) (pair? (cddr operands))))
  (define (from-the-left expand)
    (lambda (expr operands block)
      (if (three-operands? operands)
	  (let loop ((result (expand #f (list (car operands) (cadr operands)) block)) (rest (cddr operands)))
	    (if (pair? rest)
		(loop (expand (and (null? (cdr rest)) expr) (list result (car rest)) block) (cdr rest))
		result))
	  (expand expr operands block))))
  (define (inverse expand accumulate) ; a - (b + c + ...) , a / (b * c * ...)
    (lambda (expr operands block)
      (if (three-operands? operands)
	  (expand expr (list (car operands) (accumulate #f (cdr operands) block)) block)
	  (expand expr operands block))))
  (let* ((sum (from-the-left (expansion '+)))
	 (product (from-the-left (expansion '*)))
	 (new (list (cons '+ sum)
		    (cons '* product)
		    (cons '- (inverse (expansion '-) sum))
		    (cons '/ (inverse (expansion '/) product)))))
    (environment-assign! optimizer 'usual-integrations/expansion-values
      (map (lambda (name expand) (cond ((assq name new) => cdr) (else expand)))
	   names values))))

;; (compile-r7rs file) : as cf ; (compile-r7rs file bin com) : the intermediate file (sf) and the compiled file are given
(define compile-r7rs
  (let* ((database (->environment '(runtime library database)))
	 (copy-library-db (environment-lookup database 'copy-library-db))
	 (current-library-db (environment-lookup database 'current-library-db))
	 (db-table (environment-lookup database '%db-table)))
    ;; the names are read with the case : (Scheme+ x) is not (scheme+ x)
    (define (library-names-of file)
      (parameterize ((param:reader-fold-case? #f))
	(call-with-input-file file
	  (lambda (port)
	    (let loop ((names '()))
	      (let ((form (read port)))
		(cond ((eof-object? form) names)
		      ((and (pair? form) (eq? (car form) 'define-library)) (loop (cons (cadr form) names)))
		      (else (loop names)))))))))
    ;; the syntax-r7rs-source of MIT Scheme copies once more the data base that it receives. The procedures are looked up at each
    ;; call : hygiene.scm , that can be loaded after this file , replaces r7rs-source->scode-file
    (let ((sf-top-level (->environment '(scode-optimizer top-level)))
	  (loader (->environment '(runtime library loader))))
      (environment-define sf-top-level 'new-library-db (lambda (#!optional name) (current-library-db)))
      (environment-define sf-top-level 'syntax-r7rs-source
	(lambda (source db)
	  ((environment-lookup loader 'register-r7rs-source!) source db)
	  ((environment-lookup loader 'r7rs-source->scode-file) source))))
    (lambda (file #!optional bin com)
      ;; a copy of the data base , without the libraries of the file , during the whole compilation : the macros that ask for a
      ;; library at expansion time (overload-operator with the name of a library) find the one that the compiler has loaded
      (parameterize ((current-library-db (let ((db (copy-library-db (current-library-db))))
					   (for-each (lambda (name) (hash-table-delete! (db-table db) name)) (library-names-of file))
					   db)))
	(if (default-object? bin)
	    (cf file)
	    (begin
	      (sf file (->namestring (merge-pathnames bin)))
	      (cbf (->namestring (merge-pathnames bin)) (->namestring (merge-pathnames com)))))))))
