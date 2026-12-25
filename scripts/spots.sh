#!/bin/bash
# spots.sh out "spots" "spots" : places with the interface showing, each group in its own run
S=@WORK@; cd /home/user/hearthmoor; O=$S/$1; shift; mkdir -p $O; k=0
for m in "$@"; do k=$((k+1)); (LP_NUM_THREADS=1 OUT=$O SPOTS="$m" XDG_DATA_HOME=$S/home_sp_$k timeout ${T:-130} xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x720 -- --probe 2>&1 | grep -a "ERROR" -A4 | awk '!a[$0]++' | head -8) & done; wait
