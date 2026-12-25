#!/bin/bash
S=@WORK@; cd /home/user/hearthmoor; cp $S/probe_rooms.gd tests/probe.gd
one() { k=$1; O=$S/ld_$k; mkdir -p $O; rm -f $O/*; OUT=$O LP_NUM_THREADS=1 WHERE="$(python3 $S/land_pics.py $k)" XDG_DATA_HOME=$S/home_ld$k timeout 220 xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 --resolution 1280x720 -- --probe > $S/ld_$k.log 2>&1; }
export -f one; export S; for k in 0 1 2 3 4 5 6; do echo $k; done | xargs -P 4 -I{} bash -c 'one {}'; cp $S/probe_spots.gd tests/probe.gd
python3 - <<'P'
import glob; from PIL import Image, ImageDraw
S='@WORK@/'
for k in range(7):
    l=sorted(glob.glob(S+'ld_%d/*.png'%k)); W=Image.new('RGB',(1920,1440))
    for i,f in enumerate(l): W.paste(Image.open(f).convert('RGB').resize((640,360)),((i%3)*640,(i//3)*360)); ImageDraw.Draw(W).text(((i%3)*640+5,(i//3)*360+4),str(k*12+i),fill='yellow')
    W.save(S+'ld_%d.jpg'%k,quality=82); print(k,len(l))
P
