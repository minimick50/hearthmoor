#!/bin/bash
# house_pic.sh "|x|z|zoom|pitch|yaw;..." : the player's own house, finished with the first, second, third and fourth of everything -> $S/hs_1.jpg ... hs_4.jpg
S=@WORK@; cd /home/user/hearthmoor; cp $S/probe_house.gd tests/probe.gd; WH=${1:-"|71|37|10|50;|70|32|9|50;|66|37|9|50;|75|32|9|50;|75|38|9|50;|66|32|9|50;|67|43|11|40"}
for t in ${T:-1 3}; do (mkdir -p $S/hs_$t; rm -f $S/hs_$t/*; LP_NUM_THREADS=2 TIER=$t OUT=$S/hs_$t WHERE="$WH" XDG_DATA_HOME=$S/home_hs$t timeout 100 xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 --resolution 1280x720 -- --probe > $S/hs_$t.log 2>&1; grep -a "SCRIPT ERROR" -A2 $S/hs_$t.log | head -4) & done; wait; cp $S/probe_spots.gd tests/probe.gd
python3 - <<'P'
import glob; from PIL import Image
S='@WORK@/'
for t in "1234":
    l=sorted(glob.glob(S+'hs_%s/*.png'%t))
    if not l: continue
    W=Image.new('RGB',(1920,540*((len(l)+1)//2)))
    for i,f in enumerate(l): W.paste(Image.open(f).convert('RGB').resize((960,540)),((i%2)*960,(i//2)*540))
    W.save(S+'hs_%s.jpg'%t,quality=86); print(t,len(l))
P
