#!/bin/bash
# hands.sh part… : the click tests with fingers, on a screen the shape of a phone's, four at a time
S=@WORK@; cd ${PROJ:-/home/user/hearthmoor}; export S
printf '%s\n' "$@" | xargs -P 4 -I{} bash -c 'HANDS=fingers XDG_DATA_HOME=$S/home_h{} LP_NUM_THREADS=1 timeout 175 xvfb-run -a -s "-screen 0 1740x740x24" godot --path . --rendering-driver opengl3 --resolution 1726x720 -- --clicks {} > $S/hands_{}.log 2>&1; echo "== {}: $(grep TOTAL $S/hands_{}.log)"; grep "FAIL\|SCRIPT ERR" -A1 $S/hands_{}.log | grep -v "^--\|^   *at:" | cut -c1-330'
