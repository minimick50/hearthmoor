#!/bin/bash
# Imports what is new, then starts the game for a moment without a screen: every script that is used gets compiled, and each mistake is printed once.
S=@WORK@; cd /home/user/hearthmoor
timeout 200 godot --headless --path . --import > $S/chk_i.log 2>&1
XDG_DATA_HOME=$S/home_chk timeout 60 godot --headless --path . --quit-after 3 > $S/chk_r.log 2>&1
cat $S/chk_i.log $S/chk_r.log | grep -a "Parse Error\|Compile Error\|SCRIPT ERROR\|Invalid\|DB has no table" -A1 | grep -v "Failed to compile depended\|^--\|gd:0)" | awk '!a[$0]++' | head -${H:-30}
