#!/bin/bash
# run-tests.sh : the tests of Scheme+ for MIT Scheme
# each tests/NAME+.scm (Scheme+) is converted by curly-infix2prefix4mit (sweet-infix2prefix4mit for the files NAME-sweet+.scm ,
# written in sweet-expressions) , then interpreted (default) or compiled and run (--compiled) ; the failed checks are printed
# (tests/rackunit.sld) , then the counts of each test. The tests run at the same time (JOBS , by default 4).
# Scheme+ must be compiled before (make) ; MIT Scheme is the one given to make , or MIT=/path/of/mit-scheme
# Usage : tests/run-tests.sh [--compiled] [NAME ...]   (default : all the tests)
export R=$(cd "$(dirname "$0")/.." && pwd)
export MIT=${MIT:-$(cat "$R/.mit" 2>/dev/null || echo mit-scheme)}
export compiled=no; [ "$1" = --compiled ] && { compiled=yes; shift; }
export T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
export FIND="(parameterize ((param:hide-notifications? #t)) (find-scheme-libraries! \"$T/lib/\"))"
mit() { "$MIT" --quiet --no-init-file "$@" < /dev/null 2>&1; }
export -f mit
# the library (tests rackunit) , compiled
mkdir -p "$T/lib/tests"
mit --load "$R/mit/scheme+.scm" --load "$R/mit/compile.scm" --eval "(compile-r7rs \"$R/tests/rackunit.sld\" \"$T/rackunit.binld\" \"$T/lib/tests/rackunit.comld\")" \
    --eval '(exit 0)' > "$T/rackunit.log" || { tail -20 "$T/rackunit.log"; exit 1; }
one() {
  n=$1; cd "$T" || exit 1
  case $n in *-sweet) parser=sweet-infix2prefix4mit ;; *) parser=curly-infix2prefix4mit ;; esac
  "$R/$parser" "$R/tests/$n+.scm" > "$n.scm" 2> "$n.err" || { echo "$n : the conversion failed"; tail -5 "$n.err"; return 1; }
  if [ $compiled = yes ]; then
    mit --load "$R/mit/scheme+.scm" --load "$R/mit/compile.scm" --eval "$FIND" --eval "(compile-r7rs \"$n.scm\")" --eval '(exit 0)' > "$n.log" &&
      [ -f "$n.com" ] || { echo "$n : the compilation failed"; tail -15 "$n.log"; return 1; }
    mit --load "$R/mit/libraries.scm" --eval "$FIND" --load "$n.com" > "$n.out"
  else
    mit --load "$R/mit/scheme+.scm" --eval "$FIND" --load "$n.scm" > "$n.out"
  fi
  e=$?; cat "$n.out"; grep -q ' checks passed , 0 failed$' "$n.out" && [ $e = 0 ]
}
export -f one
names="$*"; [ -z "$names" ] && names=$(cd "$R/tests" && ls *+.scm | sed 's/+\.scm$//')
# the output of a test is printed when it is finished
printf '%s\n' $names | xargs -P "${JOBS:-4}" -I{} bash -c 'o=$(one "$1"); s=$?; printf "%s\n" "$o"; exit $s' _ {}
[ $? = 0 ]
