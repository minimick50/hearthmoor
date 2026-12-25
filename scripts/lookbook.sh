#!/bin/bash
# lookbook.sh out : pictures of every person, creature, thing and place into $S/out. Four at a time, the same way every time.
S=@WORK@; cd ${PROJ:-/home/user/hearthmoor}; O=$S/$1; mkdir -p $O; cp $S/lookbook.gd tests/probe.gd
for w in ${2:-people props places}; do for k in 0 1 2 3; do echo "$w $k"; done; done | OUT=$O S=$S xargs -P 4 -L 1 bash -c 'WHAT=$0 PART=$1 PARTS=4 LP_NUM_THREADS=1 XDG_DATA_HOME=$S/home_lb_$0_$1 timeout ${T:-280} xvfb-run -a -s "-screen 0 1600x900x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution 1600x900 -- --probe 2>&1 | grep -a "ERROR" -A3 | awk "!a[\$0]++" | head -6 | cut -c1-200'
cat $O/people_?.txt | sort > $O/people.txt; cat $O/props_?.txt | sort > $O/props.txt; rm -f $O/*_?.txt; cp $S/probe_spots.gd tests/probe.gd; ls $O | wc -l
