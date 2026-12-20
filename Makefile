# Makefile of Scheme+ for MIT Scheme (MIT/GNU Scheme 12.1)
# author: Damien Mattei

# make           : compiles mit/hygiene.scm , the libraries of Scheme+ in the order of their dependencies , then (Scheme+) , the
#                  libraries of the parser (SRFI-105 NAME) , the parser curly-infix2prefix4mit , and the reader of SRFI 110 with
#                  the parser sweet-infix2prefix4mit ; the compiled files are written in lib/ (mit/build.scm). Only what has
#                  changed is compiled again.
#                  make MIT=/path/bin/mit-scheme the first time when mit-scheme is not in the PATH (the path is kept in .mit)
# make test      : the checks of mit/hygiene.scm (tests/hygiene.sh) , of the type annotation (tests/annotation.sh) , of the place
#                  of the errors (tests/errors.sh) , the tests of Scheme+ interpreted , then compiled (tests/run-tests.sh) , and
#                  the test suite of the sweet-expressions (tests/run-sweet-testsuite.scm)
# make examples  : converts and compiles the examples (examples/Makefile)
# make clean     : removes lib/ , build/ , the compiled files of mit/ and the ones of the examples
# To interpret or to compile a converted program : see mit/scheme+.scm ; to run a compiled program : mit/libraries.scm

SHELL := /bin/bash

MIT := $(or $(MIT),$(shell cat .mit 2>/dev/null),mit-scheme)

# the libraries of Scheme+ , each one after the libraries it imports
ORDER=mit-names mit-compat match syntax-case-expander syntax-case defvar alternating-parameters atom bitwise block condx conjunction \
	declare disjunction exponential exponentiation factorial flonum-fixnum increment insert int list \
	little-greater-or-equal map-nested modulo multiply not-equal overload-for-syntax overload recursive-apply replace \
	return set-values-plus slice source-locations square-and-cubic-root syntax when-unless while-do for-next-step \
	lambda+ def-function defun operators-list infix if-parser range array superscript program-type operators \
	if-then-else type superscript-parser plus-minus-parser parser-declarations n-arity infix-prefix \
	infix-prefix-postfix in-equalities pratt-infix-parser infix-with-precedence-to-prefix parse-square-brackets nfx \
	care-of-quotes bracket-apply-for-syntax bracket-apply repeat-until def def-nfx assignment

# the libraries of the parser (SRFI 105) , in the order of their dependencies
PARSER_ORDER=scheme-types racket-types loops SRFI-105-curly-infix annot+ mit-types parser-common mit-writer

LIBRARIES=$(patsubst %,Scheme+/%.sld,$(ORDER)) Scheme+.sld $(patsubst %,SRFI-105/%.sld,$(PARSER_ORDER)) curly-infix2prefix4mit.scm \
	SRFI-110/kernel.sld sweet-infix2prefix4mit.scm

all: .mit mit/hygiene.com
	@mkdir -p lib/Scheme+ lib/SRFI-105 lib/SRFI-110 build/Scheme+ build/SRFI-105 build/SRFI-110
	@$(MIT) --quiet --no-init-file --load mit/build.scm -- $(LIBRARIES) < /dev/null

# the version is checked : mit/hygiene.scm replaces procedures of MIT Scheme 12.1
.mit:
	@$(MIT) --quiet --no-init-file --load mit/version.scm < /dev/null
	@echo "$(MIT)" > .mit

mit/hygiene.com: mit/hygiene.scm
	@echo COMPILING $<
	@cd mit && $(MIT) --quiet --no-init-file --load compile-hygiene.scm < /dev/null > /dev/null

test: all
	tests/hygiene.sh $(MIT)
	tests/annotation.sh $(MIT)
	tests/errors.sh
	MIT=$(MIT) tests/run-tests.sh
	MIT=$(MIT) tests/run-tests.sh --compiled
	cd tests && $(MIT) --quiet --no-init-file --load ../mit/libraries.scm --load run-sweet-testsuite.scm < /dev/null

examples: all
	$(MAKE) -C examples

clean:
	rm -rf lib build examples/output_files_directory
	rm -f mit/hygiene.com mit/hygiene.bin mit/hygiene.bci

.PHONY: all test examples clean
