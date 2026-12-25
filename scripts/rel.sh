#!/bin/bash
# rel.sh old new : bumps the version, commits, builds, tries the Windows and Linux builds, and two games in a room. Nothing is published.
S=@WORK@; cd /home/user/hearthmoor; o=$1; n=$2
sed -i "s/config\/version=\"$o\"/config\/version=\"$n\"/" project.godot; sed -i "s/${o//./\\.}\.0/$n.0/g" export_presets.cfg; echo "version: $(grep -c "$n" project.godot) $(grep -c "$n.0" export_presets.cfg)"
git checkout -q HEAD -- data; bash $S/commit.sh /home/user/hearthmoor "$n" > /dev/null; timeout 290 bash $S/release.sh > $S/release.log 2>&1; echo "release errors: $(grep -c ERROR $S/release.log)"; grep "errors, exit" $S/release.log || { echo "NOTHING WAS BUILT"; tail -3 $S/release.log; exit 1; }
cp builds/windows/*.exe $S/win/; (bash $S/verify.sh > $S/verify.log 2>&1 &) ; (cd $S/win; timeout 110 env -i W1=32 W2=16 PATH=/usr/bin:/bin:/usr/local/bin xvfb-run -a -s "-screen 0 1280x720x24" bash $S/win/go.sh > $S/win/go.log 2>&1); for i in $(seq 20); do pgrep -f verify.sh > /dev/null || break; sleep 4; done; tail -2 $S/verify.log | cut -c1-200; tail -2 $S/win/go.log | cut -c1-200
cd $S; bash rooms.sh start > /dev/null 2>&1; sleep 3; timeout 200 bash pair2.sh > pair2.log 2>&1; python3 same.py 2>&1 | tail -1 | cut -c1-240; bash rooms.sh stop > /dev/null 2>&1
python3 - <<'P'
from PIL import Image
S='@WORK@/'; W=Image.new('RGB',(1600,900))
for i,f in enumerate(['win/w1.png','win/w2.png','lin1.png','lin2.png']): W.paste(Image.open(S+f).convert('RGB').resize((800,450)),((i%2)*800,(i//2)*450))
W.save(S+'z.jpg',quality=80)
P
ls -la /home/user/hearthmoor/play/*.zip | awk '{print $5,$9}'; date -u +%T
