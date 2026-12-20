;; libraries.scm : MIT Scheme finds then the compiled libraries of Scheme+ (lib/) , without the messages of its loader.
;; A compiled program needs only this file :
;;   mit-scheme --quiet --load <Scheme+>/mit/libraries.scm --load prog.com --eval '(exit 0)' < /dev/null

(parameterize ((param:hide-notifications? #t))
  (find-scheme-libraries! (merge-pathnames "../lib/" (directory-pathname (current-load-pathname)))))
