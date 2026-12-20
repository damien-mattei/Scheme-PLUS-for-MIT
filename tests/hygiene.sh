#!/bin/bash
# The checks of mit/hygiene.scm and mit/compile.scm : three libraries and a program (tests/hygiene/) , interpreted and compiled.
# usage : tests/hygiene.sh [mit-scheme]   (make before)
M=${1:-mit-scheme}; R=$(cd "$(dirname "$0")/.." && pwd); T=$R/build/tests; mkdir -p "$T/lib" "$T/src"; cd "$T" || exit 1
cp "$R"/tests/hygiene/*.sld src/; cp "$R/tests/hygiene/prog.scm" .
clean() { grep -v '^; *\(Load\|Reg\|Dereg\|Gen\|Comp\|\.\.\.\|Warning: Unref\)' | sed 's/#\[compiled-procedure [^]]*\]/#[list]/'; }
mit() { timeout 60 "$M" --quiet --no-init-file "$@" --eval '(exit 0)' < /dev/null 2>&1 | clean; }
F="(find-scheme-libraries! \"$R/lib/\")"
mit --load "$R/mit/hygiene" --eval "$F" --eval '(find-scheme-libraries! "src/")' --load prog.scm > interpreted.txt &
{ mit --load "$R/mit/compile.scm" --load "$R/mit/hygiene" --eval "$F" \
      --eval '(for-each (lambda (l) (let ((com (string-append "lib/" l ".comld"))) (compile-r7rs (string-append "src/" l ".sld") (string-append l ".binld") com) (find-scheme-libraries! com))) (list "a" "b" "c"))' \
      --eval '(compile-r7rs "prog.scm" "prog.bin" "prog.com")'
  mit --eval "$F" --eval '(find-scheme-libraries! "lib/")' --load prog.com; } > compiled.txt &
wait; s=0
clean < "$R/tests/hygiene/expected.txt" > expected.txt
for o in interpreted compiled; do
  if diff expected.txt $o.txt; then echo "hygiene , $o : ok"; else echo "hygiene , $o : FAILED"; s=1; fi
done; exit $s
