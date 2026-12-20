# Makefile of the examples of Scheme+ for MIT Scheme
# author: Damien Mattei

# make : converts the Scheme+ files of this directory (*+.scm) in output_files_directory/ (the files *-sweet+.scm , written
#        in sweet-expressions (SRFI 110) , with sweet-infix2prefix4mit , the other ones with curly-infix2prefix4mit) : a
#        program NAME+.scm gives output_files_directory/NAME.scm , the library matrix-by-vectors+.scm gives
#        output_files_directory/lib/matrix-by-vectors.sld ; then compiles the library (lib/matrix-by-vectors.comld) and the
#        programs (NAME.com)
# make sssdyna          : runs the compiled program SssDyna (the subset sum problem)
# make sssdyna-script   : the converted program is interpreted (the libraries of Scheme+ are the compiled ones)
# make sweet            : runs the compiled program example-sweet (written in sweet-expressions , SRFI 110)
# make sweet-script     : the converted program is interpreted
# make retro            : runs the compiled program of the back propagation v3 (by vectors , translated from Scheme+ for
#                         Racket , the library of matrices (matrix-by-vectors) , a record , a fixed seed)
# make retro-script     : the converted program is interpreted , the library of matrices is compiled (slower)
# make clean
# Scheme+ for MIT Scheme must be compiled first (make) in the directory SCHEME_PLUS_FOR_MIT :
#   make SCHEME_PLUS_FOR_MIT=/path/to/Scheme+/for/MIT
# The benchmarks are in benchmarks/ (benchmarks/run-benchmarks.sh).

SHELL := /bin/bash

# the directory of Scheme+ for MIT Scheme , compiled
SCHEME_PLUS_FOR_MIT = ..
SP := $(abspath $(SCHEME_PLUS_FOR_MIT))

# the MIT Scheme that compiled Scheme+ (written by make in .mit)
MIT ?= $(or $(shell cat $(SP)/.mit 2>/dev/null),mit-scheme)

PARSER = $(SP)/curly-infix2prefix4mit
SWEET_PARSER = $(SP)/sweet-infix2prefix4mit

# sub directory where the converted files and the compiled programs and library are written
OUT = output_files_directory

PROGRAMS = SssDyna example-sweet exo_retropropagationNhidden_layers_matrix_v3_by_vectors4mit
RETRO = exo_retropropagationNhidden_layers_matrix_v3_by_vectors4mit
LIBRARY = matrix-by-vectors

# MIT Scheme finds the library (matrix-by-vectors) in lib/ , without the messages of its loader
FIND = --eval '(parameterize ((param:hide-notifications? \#t)) (find-scheme-libraries! "$(OUT)/lib/"))'
START = $(MIT) --quiet --no-init-file
END = --eval '(exit 0)' < /dev/null

all: $(OUT)/lib/$(LIBRARY).comld $(addprefix $(OUT)/,$(addsuffix .com,$(PROGRAMS)))

# the converted files are kept , an empty file after an error is not
.SECONDARY:
.DELETE_ON_ERROR:

$(OUT)/lib:
	mkdir -p $@

# a file in sweet-expressions (the rule with the shorter stem is chosen by make)
$(OUT)/%-sweet.scm: %-sweet+.scm | $(OUT)/lib
	@echo CONVERTING $< :
	$(SWEET_PARSER) $< > $@

$(OUT)/%.scm: %+.scm | $(OUT)/lib
	@echo CONVERTING $< :
	$(PARSER) $< > $@

$(OUT)/lib/%.sld: %+.scm | $(OUT)/lib
	@echo CONVERTING $< :
	$(PARSER) $< > $@

# the messages of the compiler are in NAME.log
COMPILE = $(START) --load $(SP)/mit/scheme+.scm --load $(SP)/mit/compile.scm $(FIND) --eval '(compile-r7rs "$<")' $(END)

$(OUT)/lib/%.comld: $(OUT)/lib/%.sld
	@echo COMPILING $<
	@$(COMPILE) > $(OUT)/$*.log 2>&1 && [ $@ -nt $< ] || { tail -15 $(OUT)/$*.log; rm -f $@; exit 1; }

# a program , compiled after the library that it may import
$(OUT)/%.com: $(OUT)/%.scm $(OUT)/lib/$(LIBRARY).comld
	@echo COMPILING $<
	@$(COMPILE) > $(OUT)/$*.log 2>&1 && [ $@ -nt $< ] || { tail -15 $(OUT)/$*.log; rm -f $@; exit 1; }

RUN = $(START) --load $(SP)/mit/libraries.scm $(FIND) --load $< $(END)
SCRIPT = $(START) --load $(SP)/mit/scheme+.scm $(FIND) --load $< $(END)

sssdyna: $(OUT)/SssDyna.com
	$(RUN)

sssdyna-script: $(OUT)/SssDyna.scm
	$(SCRIPT)

sweet: $(OUT)/example-sweet.com
	$(RUN)

sweet-script: $(OUT)/example-sweet.scm
	$(SCRIPT)

retro: $(OUT)/$(RETRO).com
	$(RUN)

retro-script: $(OUT)/$(RETRO).scm $(OUT)/lib/$(LIBRARY).comld
	$(SCRIPT)

clean:
	rm -rf $(OUT)

.PHONY: all clean sssdyna sssdyna-script sweet sweet-script retro retro-script
