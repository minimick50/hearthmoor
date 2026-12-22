#!/bin/bash
# usage: td.sh suite...   runs headless suites of the dev copy side by side (DIR= to use another copy)
S=/tmp/claude-0/s/547750575692/scratchpad; cd ${DIR:-$S/dev}; T=$(basename $PWD)
for s in "$@"; do (XDG_DATA_HOME=$S/home_${T}_$s timeout ${T0:-150} godot --headless --path . -- --test $s > $S/dt_${T}_$s.log 2>&1; echo "exit $?" >> $S/dt_${T}_$s.log) & done; wait
for s in "$@"; do echo "== $s: $(grep TOTAL $S/dt_${T}_$s.log) $(tail -1 $S/dt_${T}_$s.log)"; grep -E "FAIL|SCRIPT ERROR|^ERROR" -A1 $S/dt_${T}_$s.log | grep -v "^--" | cut -c1-${C:-230} | awk '!a[$0]++' | head -${L:-12}; done
