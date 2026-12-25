#!/bin/bash
# close.sh id,id,... : each animal close up from three sides -> $S/close.jpg (three a row)
S=@WORK@; cd /home/user/hearthmoor; mkdir -p $S/cl; rm -f $S/cl/*; cp $S/probe_close.gd tests/probe.gd
OUT=$S/cl WHO=$1 XDG_DATA_HOME=$S/home_cl timeout 120 xvfb-run -a -s "-screen 0 640x400x24" godot --path . --rendering-driver opengl3 --resolution 640x400 -- --probe > $S/close.log 2>&1; grep -a "SCRIPT ERROR" -A1 $S/close.log | head -4; cp $S/probe_spots.gd tests/probe.gd
python3 - <<'P'
import glob; from PIL import Image
S='@WORK@/'; l=sorted(glob.glob(S+'cl/*.png')); h=(len(l)+2)//3; W=Image.new('RGB',(1536,400*h))
for i,f in enumerate(l): W.paste(Image.open(f).convert('RGB').resize((512,400)),((i%3)*512,(i//3)*400))
W.save(S+'close.jpg',quality=85); print(len(l))
P
