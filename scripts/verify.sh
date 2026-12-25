#!/bin/bash
# runs the web and linux builds with an old save and reports errors
S=@WORK@; mkdir -p $S/home_lin/godot/app_userdata/Hearthmoor; cp $S/old_save.json $S/home_lin/godot/app_userdata/Hearthmoor/hearthmoor_save.json
cd /home/user/hearthmoor/builds/web; python3 -m http.server 8765 >/dev/null 2>&1 & H=$!
cd $S; (XDG_DATA_HOME=$S/home_lin timeout 50 xvfb-run -a -s "-screen 0 1280x720x24" bash $S/lin5.sh >/dev/null 2>&1) & L=$!
timeout 70 node web4.js; wait $L; kill $H; echo "linux errors: $(grep -c ERROR $S/lin_run.log)"
python3 - <<'P'
import json,math
S='@WORK@/'
d=json.load(open(S+'home_lin/godot/app_userdata/Hearthmoor/hearthmoor_save.json'));o=json.load(open(S+'old_save.json'))
old=[0,0];new=[0,0];p=q=0.0
for l in range(1,127):
    q+=math.floor(l+300*2**(l/7));old.append(int(q//4));p+=round(60+25*l+9000*(l/50)**4.26);new.append(int(p))
lv=lambda x,t,m:max(l for l in range(1,m+1) if x>=t[l])
same=all((lambda a,b:b==(100 if a>=99 else a))(lv(o['xp'][k],old,99),lv(d['xp'][k],new,100)) for k in o['xp'])
print('old save kept:',same,sum(1 for i in d['inv'] if i)==sum(1 for i in o['inv'] if i))
P
