#!/bin/bash
# a_chk.sh <id> : import the copy and list script errors. No output means it is fine. About 10 s.
S=/tmp/claude-0/s/547750575692/scratchpad; cd $S/w/$1 || exit 1
XDG_DATA_HOME=$S/home_w_$1 $S/slot.sh timeout 100 godot --headless --path . --import > $S/w_$1_imp.log 2>&1
grep -E "SCRIPT ERROR|Parse Error|ERROR" -A1 $S/w_$1_imp.log | grep -v "^--" | paste - - | grep -v "Failed to compile depended\|because of a parser error\|Failed to load script\|Failed to create an autoload\|doesn't have a set type\|_load_from_buffer\|png" | sort -u | cut -c1-260 | head -12
