# Makefile of the bootstrapping of the type annotation of Scheme+ for MIT Scheme
# author: Damien Mattei

# The type annotation is written in Scheme+ (annot+.scm of this directory) : the converter of MIT Scheme converts it into
# the library SRFI-105/annot+.sld , which the converter uses (bootstrapping , as in SRFI 105 for Racket and in Scheme+
# for Guile and Kawa).
#   make         : converts annot+.scm into parsed_files_directory/annot+.sld , with the converter and the libraries
#                  compiled in the directory of Scheme+ for MIT Scheme (make in that directory first)
#   make diff    : compares it with the installed library SRFI-105/annot+.sld
#   make install : copies it into SRFI-105/annot+.sld ; then compile again (make in the directory of Scheme+ for
#                  MIT Scheme : the library and the converter) ; after make install and make , a new make here must give
#                  the same file
#   make clean   : removes the converted file
# SRFI-105/annot+.sld is generated : never edit it , edit annot+.scm of this directory.

SHELL := /bin/bash

# the directory of Scheme+ for MIT Scheme , with its libraries and its converter compiled
SCHEME_PLUS_FOR_MIT=../..

PARSER:=$(SCHEME_PLUS_FOR_MIT)/curly-infix2prefix4mit

MODULE_DIRECTORY=parsed_files_directory

INSTALL_DIRECTORY=..

OBJECT=$(MODULE_DIRECTORY)/annot+.sld

all: $(OBJECT)

$(MODULE_DIRECTORY):
	mkdir $@

# an empty file after an error would stop the next calls of make
.DELETE_ON_ERROR:

$(MODULE_DIRECTORY)/annot+.sld: annot+.scm $(PARSER) | $(MODULE_DIRECTORY)
	@echo CONVERTING $< :
	$(PARSER) $< > $@

diff: $(OBJECT)
	diff $(INSTALL_DIRECTORY)/annot+.sld $(OBJECT) && echo "the converted file is the installed one"

install: $(OBJECT)
	@echo "Installing the converted file in $(INSTALL_DIRECTORY) :"
	cp $(OBJECT) $(INSTALL_DIRECTORY)/annot+.sld
	@echo "Done : compile it (make in the directory of Scheme+ for MIT Scheme)."

clean:
	rm -rf $(MODULE_DIRECTORY)

.PHONY: all diff install clean
