#!/bin/bash
# small.sh out size fingers "a,b" ... : windows at a size, each group in its own run
S=@WORK@; cd /home/user/hearthmoor; O=$S/$1; Z=$2; F=$3; shift 3; rm -rf $O; mkdir -p $O; cp $S/probe_small.gd tests/probe.gd; k=0
for g in "$@"; do k=$((k+1)); (LP_NUM_THREADS=1 FINGERS=$F WHAT=$g OUT=$O XDG_DATA_HOME=$S/home_sm_$k timeout 100 xvfb-run -a -s "-screen 0 ${Z}x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution $Z -- --probe 2>&1 | grep -a "ERROR" -A3 | awk '!a[$0]++' | head -6) & done; wait; cp $S/probe_spots.gd tests/probe.gd
