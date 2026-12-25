#!/bin/bash
# least.sh pack,pack pack ... : each group of packs' own checks, with somebody who has only what each quest asks for
S=@WORK@; cd /home/user/hearthmoor; cp $S/probe_least.gd tests/probe.gd; rm -f $S/least_*.log; i=0
for l in "$@"; do i=$((i+1)); (DO=$l XDG_DATA_HOME=$S/home_ls$i timeout ${T:-112} godot --headless --path . -- --probe > $S/least_$i.log 2>&1) & done; wait 2>/dev/null; cp $S/probe_spots.gd tests/probe.gd; echo "ended: $(grep -al "^END" $S/least_?.log | wc -l) of $i"
grep -ah "SCRIPT ERROR" -A1 $S/least_?.log | grep -a "at:" | sort | uniq -c | cut -c1-150; grep -ah "^N \[[a-z]\|^F \[[a-z]\|^D " $S/least_?.log | cut -c1-${W:-300} | awk '!a[$0]++'
