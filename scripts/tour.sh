#!/bin/bash
# tour.sh [level] : what a player of that level sees, in pictures with everything on the screen ($S/tour, and a sheet in $S/tour_N.jpg)
S=@WORK@; cd ${PROJ:-/home/user/hearthmoor}; export LV=${1:-15}; cp $S/${P:-probe_tour}.gd tests/probe.gd; export S
e=$(timeout 40 godot --headless --path . --check-only --script res://tests/probe.gd 2>&1 | grep -A1 "Parse Error" | head -4); [ -n "$e" ] && { echo "WILL NOT LOAD $e"; cp $S/probe_spots.gd tests/probe.gd; exit 1; }
rm -rf $S/tour; for k in 0 1 2 3; do echo $k; done | xargs -P 4 -I{} bash -c 'OUT=$S/tour PART={} LP_NUM_THREADS=1 XDG_DATA_HOME=$S/home_t{} timeout ${T:-170} xvfb-run -a -s "-screen 0 1600x1000x24" godot --path . --rendering-driver opengl3 --resolution ${RES:-1280x720} -- --probe > $S/tour_{}.log 2>&1'
grep -ah "SCRIPT" -A2 $S/tour_?.log | cut -c1-160 | head; cp $S/probe_spots.gd tests/probe.gd
python3 - <<'P'
from PIL import Image, ImageDraw
import os
S="@WORK@/"; fs=sorted(os.listdir(S+"tour")); print(len(fs), " ".join(fs))
for k in range(0,len(fs),4):
    W=Image.new("RGB",(1920,1080))
    for i,f in enumerate(fs[k:k+4]): m=Image.open(S+"tour/"+f).convert("RGB"); m.thumbnail((960,540)); ImageDraw.Draw(m).text((4,526),f,fill="white"); W.paste(m,((i%2)*960,(i//2)*540))
    W.save(S+"tour_%d.jpg"%(k//4),quality=86)
P
