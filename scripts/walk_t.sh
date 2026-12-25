#!/bin/bash
# walk.sh : three long walks at once with everything running (probe_walk_t.gd), and which script made the longest pictures long
S=@WORK@; cd ${PROJ:-/home/user/hearthmoor}; cp $S/probe_walk_t.gd tests/probe.gd
pkill -f "resolution 320x200"; timeout 40 godot --headless --path . --check-only --script res://tests/probe.gd 2>&1 | grep -A1 "Parse Error" | head -4
for k in 0 1 2; do echo $k; done | S=$S xargs -P 3 -I{} bash -c 'PART={} XDG_DATA_HOME=$S/home_w{} LP_NUM_THREADS=1 timeout ${T:-200} xvfb-run -a -s "-screen 0 400x260x24" godot --path . --rendering-driver opengl3 --resolution 320x200 -- --probe > $S/walk_{}.log 2>&1'
grep -ah "^WALK\|SCRIPT\|Parse" $S/walk_?.log | cut -c1-240; cp $S/probe_spots.gd tests/probe.gd
