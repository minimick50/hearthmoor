#!/bin/bash
# closeprop.sh id,id,... : each thing close up from the front and the side -> $S/closep.jpg (six pictures a row)
S=@WORK@; cd /home/user/hearthmoor; mkdir -p $S/cp; rm -f $S/cp/*; sed 's/	var n := 0/	var n := 0; var kk := 0/; s/n = k;/n = n;/' $S/probe_props.gd > tests/probe.gd
OUT=$S/cp WHO=$1 XDG_DATA_HOME=$S/home_cl timeout 120 xvfb-run -a -s "-screen 0 640x400x24" godot --path . --rendering-driver opengl3 --resolution 640x400 -- --probe > $S/closep.log 2>&1; grep -a "SCRIPT ERROR" -A1 $S/closep.log | head -4; cp $S/probe_spots.gd tests/probe.gd
python3 - <<'P'
import glob; from PIL import Image
S='@WORK@/'; l=sorted(glob.glob(S+'cp/*.png')); h=(len(l)+3)//4; W=Image.new('RGB',(1920,375*h))
for i,f in enumerate(l): W.paste(Image.open(f).convert('RGB').resize((480,375)),((i%4)*480,(i//4)*375))
W.save(S+'closep.jpg',quality=85); print(len(l))
P
