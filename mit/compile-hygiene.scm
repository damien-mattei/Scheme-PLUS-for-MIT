;; compiles hygiene.scm (called by the Makefile in this directory) : the expansion of the macros is much faster
(load-option 'sf)
(load-option 'compiler #t)
(cf "hygiene")
(exit (if (file-exists? "hygiene.com") 0 1))
