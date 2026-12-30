#!/bin/sh
# Builds the checker and compares what it says of each case with cases/expected.txt.
# `run-cases.sh new` writes that file again, after a change that was wanted.
# Needs OCaml 4.14 or later.
cd "$(dirname "$0")" || exit 2
b=$(mktemp -d) && cp check.ml "$b" && (cd "$b" && ocamlc -o check check.ml) || exit 2
for f in cases/*.core; do echo "### $f"; "$b/check" "$f"; done > "$b/out"
if [ "$1" = new ]; then cp "$b/out" cases/expected.txt; fi
diff cases/expected.txt "$b/out" && echo "all as expected"
