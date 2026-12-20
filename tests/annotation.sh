#!/bin/bash
# annotation.sh [MIT-SCHEME] : the program annotation/prog+.scm (ANNOTATION-ON) and its library , converted , then interpreted
# and compiled , must print expected.txt
D=$(cd "$(dirname "$0")" && pwd); R=$(dirname "$D"); M=${1:-$(cat "$R/.mit")}
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT; cd "$T" || exit 1; mkdir lib
"$R/curly-infix2prefix4mit" "$D/annotation/lib+.sld" > lib/lib.sld && "$R/curly-infix2prefix4mit" "$D/annotation/prog+.scm" > prog.scm || exit 1
FIND='(parameterize ((param:hide-notifications? #t)) (find-scheme-libraries! "lib/"))'
mit() { timeout 100 "$M" --quiet --no-init-file "$@" --eval '(exit 0)' < /dev/null 2>&1; }
mit --load "$R/mit/scheme+.scm" --eval "$FIND" --load prog.scm > interpreted
mit --load "$R/mit/scheme+.scm" --load "$R/mit/compile.scm" --eval "$FIND" --eval '(compile-r7rs "lib/lib.sld")' --eval '(compile-r7rs "prog.scm")' > log
mit --load "$R/mit/libraries.scm" --eval "$FIND" --load prog.com > compiled
s=0
for o in interpreted compiled; do
  if diff "$D/annotation/expected.txt" $o > d; then echo "annotation , $o : ok"; else echo "annotation , $o : FAILED"; head -8 d; s=1; fi
done
exit $s
