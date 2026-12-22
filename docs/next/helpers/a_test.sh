#!/bin/bash
# a_test.sh <id> <suite> [suite...] : headless tests in the copy, for example: a_test.sh kettle packs:kettle reach rules
S=/tmp/claude-0/s/547750575692/scratchpad; cd $S/w/$1 || exit 1; id=$1; shift
for s in "$@"; do n=${s//:/_}; (XDG_DATA_HOME=$S/home_w_${id}_$n $S/slot.sh timeout 170 godot --headless --path . -- --test $s > $S/wt_${id}_$n.log 2>&1) & done; wait
for s in "$@"; do n=${s//:/_}; f=$S/wt_${id}_$n.log; echo "== $s: $(grep TOTAL $f || echo 'NO TOTAL: it crashed or timed out')"; grep -E "FAIL|SCRIPT ERROR|^    [A-Z]" -A2 $f | grep -v "^--\|backtrace\|\[0\]" | cut -c1-300 | awk '!a[$0]++' | head -24; done
