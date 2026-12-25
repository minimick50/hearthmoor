#!/bin/bash
# lands.sh out hour "1,2,3" [WxH] : pictures of those parts of the open air, four at a time, and one sheet of them in z.jpg
S=@WORK@; cd /home/user/hearthmoor; cp $S/probe_land.gd tests/probe.gd; rm -rf $S/$1; W=${4:-1280x720}
IFS=, read -ra A <<< "$3"; for k in 0 1 2 3; do o=""; for i in "${!A[@]}"; do [ $((i%4)) = $k ] && o="$o,${A[$i]}"; done; [ -n "$o" ] && echo "$k ${o#,}"; done | OUT=$S/$1 HOUR=$2 S=$S W=$W xargs -P 4 -L 1 bash -c 'ONLY=$1 LP_NUM_THREADS=1 XDG_DATA_HOME=$S/home_lb_land_$0 timeout 200 xvfb-run -a -s "-screen 0 ${W}x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution $W -- --probe 2>&1 | grep -a "ERROR" -A2 | head -5'
cp $S/probe_spots.gd tests/probe.gd
python3 - $S/$1 $S/z.jpg <<'P'
from PIL import Image
import glob,sys
fs=sorted(glob.glob(sys.argv[1]+"/*.jpg")); print(len(fs)); o=Image.new("RGB",(1800,-(-len(fs)//2)*506))
for k,f in enumerate(fs): o.paste(Image.open(f).convert("RGB").resize((900,506),Image.LANCZOS),(k%2*900,k//2*506))
o.save(sys.argv[2],quality=87)
P
