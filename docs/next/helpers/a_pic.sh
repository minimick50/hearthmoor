#!/bin/bash
# a_pic.sh <id> : takes the pictures in your pack's shots() and puts them on one sheet: <copy>/../pics_<id>/sheet.png (900 px wide each, two in a row)
S=/tmp/claude-0/s/547750575692/scratchpad; cd $S/w/$1 || exit 1; O=$S/w/pics_$1; rm -rf $O; mkdir -p $O
exec 9>$S/audit/render.lock; flock -w 500 9 || { echo "render queue busy"; exit 1; }
XDG_DATA_HOME=$S/home_w_$1 LP_NUM_THREADS=2 timeout 150 xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x720 -- --shots $O pack:$1 2>&1 | grep -a "SCRIPT ERROR\|SHOTS DONE" -A2 | head -12
python3 - $O <<'P'
import sys,glob,os
from PIL import Image
f=sorted(glob.glob(sys.argv[1]+"/*.png"),key=os.path.getmtime); w,h=760,428
s=Image.new("RGB",(w*2,h*((len(f)+1)//2)))
for i,x in enumerate(f): s.paste(Image.open(x).convert("RGB").resize((w,h)),(i%2*w,i//2*h)); print(i//2+1,"left" if i%2==0 else "right",os.path.basename(x))
s.save(sys.argv[1]+"/sheet.png")
P
