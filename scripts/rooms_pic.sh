#!/bin/bash
# rooms_pic.sh out "name|dx|dz|zoom|pitch|yaw;..." : pictures of named places side by side in $S/out.jpg
S=@WORK@; cd /home/user/hearthmoor; mkdir -p $S/rm_$1; rm -f $S/rm_$1/*; cp $S/probe_rooms.gd tests/probe.gd
OUT=$S/rm_$1 WHERE="$2" XDG_DATA_HOME=$S/home_rm$1 timeout 170 xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 --resolution 1280x720 -- --probe > $S/rm_$1.log 2>&1; grep -a "SCRIPT ERROR\|handle_crash" -A2 $S/rm_$1.log | head -6
cp $S/probe_spots.gd tests/probe.gd; python3 - $1 <<'P'
import sys,glob; from PIL import Image
S='@WORK@/'; l=sorted(glob.glob(S+'rm_%s/*.png'%sys.argv[1])); n=2 if len(l)<=6 else 3; w=1920//n; h=w*9//16
W=Image.new('RGB',(1920,h*((len(l)+n-1)//n)))
for i,f in enumerate(l): W.paste(Image.open(f).convert('RGB').resize((w,h)),((i%n)*w,(i//n)*h))
W.save(S+'rm_%s.jpg'%sys.argv[1],quality=85); print(len(l),'pictures')
P
