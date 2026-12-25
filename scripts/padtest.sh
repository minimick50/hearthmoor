#!/bin/bash
# padtest.sh [part…] : the controller parts of the click tests, on a screen the size of a Steam Deck's
S=@WORK@; cd ${PROJ:-/home/user/hearthmoor}; [ $# = 0 ] && set -- pad padbag padwindows padfight
for p in "$@"; do (rm -rf $S/home_$p; XDG_DATA_HOME=$S/home_$p LP_NUM_THREADS=1 timeout ${T:-114} xvfb-run -a -s "-screen 0 1300x820x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x800 -- --clicks $p > $S/pad_$p.log 2>&1) & done; wait
for p in "$@"; do echo "== $p $(grep "TOTAL" $S/pad_$p.log)"; grep "FAIL\|SCRIPT ERR" -A2 $S/pad_$p.log | grep -v "^--\|backtrace" | cut -c1-260; done
