#!/bin/bash
# new.sh "seed do,do" ... : somebody new does these things, each group in its own run
S=@WORK@; cd /home/user/hearthmoor; cp $S/probe_new.gd tests/probe.gd
timeout 40 godot --headless --path . --check-only --script tests/probe.gd 2>&1 | grep -a "Parse Error" -A1 | head -8 | grep . && { cp $S/probe_spots.gd tests/probe.gd; exit 1; }
for q in "$@"; do set -- $q; (SEED=$1 LV=$1 DO=$2 XDG_DATA_HOME=$S/home_new_$1 timeout ${T:-100} godot --headless --path . -- --probe > $S/new_$1.log 2>&1) & done; wait; cp $S/probe_spots.gd tests/probe.gd
