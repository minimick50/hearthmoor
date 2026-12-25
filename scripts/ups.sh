#!/bin/bash
# ups.sh out "6,7,8" : pictures of those places (numbers as in the lookbook), and one sheet of them in z.jpg
S=@WORK@; cd /home/user/hearthmoor; sed "s/		if i % parts != part: continue\n		var c/&/; 0,/		if i % parts != part: continue/s//		if not str(i) in OS.get_environment(\"ONLY\").split(\",\"): continue/" $S/lookbook.gd > tests/probe.gd
grep -c 'ONLY' tests/probe.gd; rm -rf $S/$1; ONLY=$2 WHAT=places PART=0 PARTS=1 OUT=$S/$1 XDG_DATA_HOME=$S/home_lb_places_0 timeout 250 xvfb-run -a -s "-screen 0 1600x900x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution 1600x900 -- --probe 2>&1 | grep -a "ERROR" -A2 | head -5; cp $S/probe_spots.gd tests/probe.gd
python3 - $S/$1 $S/z.jpg <<'P'
from PIL import Image
import glob,sys
fs=sorted(glob.glob(sys.argv[1]+"/*.jpg")); print(len(fs)); o=Image.new("RGB",(1900,-(-len(fs)//2)*534))
for k,f in enumerate(fs): o.paste(Image.open(f).convert("RGB").resize((950,534),Image.LANCZOS),(k%2*950,k//2*534))
o.save(sys.argv[2],quality=87)
P
