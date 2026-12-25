#!/bin/bash
# ats.sh out hour "x,z;x,z" [WxH] : pictures from those tiles (YAW PITCH ZOOM may be set), and one sheet of them in z.jpg
S=@WORK@; cd /home/user/hearthmoor; cp $S/probe_land.gd tests/probe.gd; rm -rf $S/$1; W=${4:-1280x720}
for k in 0 1 2 3; do (AT="$3" PART=$k PARTS=4 OUT=$S/$1 HOUR=$2 LP_NUM_THREADS=1 XDG_DATA_HOME=$S/home_lb_land_$k timeout 250 xvfb-run -a -s "-screen 0 ${W}x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution $W -- --probe 2>&1 | grep -a "ERROR" -A2 | head -5) & done 2>/dev/null; wait 2>/dev/null
cp $S/probe_spots.gd tests/probe.gd
python3 - $S/$1 $S/z.jpg <<'P'
from PIL import Image, ImageDraw
import glob,sys
fs=sorted(glob.glob(sys.argv[1]+"/*.jpg")); print(len(fs)); W=2 if len(fs)<7 else 4; w=1900//W; h=w*9//16; o=Image.new("RGB",(W*w,-(-len(fs)//W)*h)); d=ImageDraw.Draw(o)
for k,f in enumerate(fs): o.paste(Image.open(f).convert("RGB").resize((w,h),Image.LANCZOS),(k%W*w,k//W*h)); d.text((k%W*w+4,k//W*h+3),f[-7:-4],fill="white",stroke_width=2,stroke_fill="black")
o.save(sys.argv[2],quality=87)
P
