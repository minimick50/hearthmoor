#!/bin/bash
# pr.sh probe.gd parts [seconds] : runs a probe in the background parts at once, and gives up straight away if it will not load. Logs in $S/pr_N.log
S=@WORK@; cd /home/user/hearthmoor; cp $S/$1 tests/probe.gd; N=$2; P=()
for k in $(seq 0 $((N-1))); do PART=$k PARTS=$N XDG_DATA_HOME=$S/home_od_$k timeout ${3:-250} godot --headless --path . -- --probe > $S/pr_$k.log 2>&1 & P+=($!); done
sleep 6; if grep -aq "Failed to load script \"res://tests/probe.gd\"" $S/pr_0.log; then kill ${P[@]} 2>/dev/null; echo "WILL NOT LOAD"; grep -a "Parse Error" $S/pr_0.log | head -5; fi
wait 2>/dev/null; cp $S/probe_spots.gd tests/probe.gd
