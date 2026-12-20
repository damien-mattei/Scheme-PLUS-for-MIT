;; scheme+.scm : the libraries of Scheme+ and the corrections of the macros of MIT Scheme , to interpret a converted program :
;;   mit-scheme --quiet --load <Scheme+>/mit/scheme+.scm --load prog.scm --eval '(exit 0)' < /dev/null
;; and to compile it , into prog.com :
;;   mit-scheme --quiet --load <Scheme+>/mit/scheme+.scm --load <Scheme+>/mit/compile.scm --eval '(compile-r7rs "prog.scm")' \
;;              --eval '(exit 0)' < /dev/null

(let ((directory (directory-pathname (current-load-pathname))))
  (parameterize ((param:suppress-loading-message? #t))
    (load (merge-pathnames "hygiene" directory))
    (load (merge-pathnames "libraries.scm" directory))))
