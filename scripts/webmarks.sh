#!/bin/bash
# webmarks.sh : exports a copy with a stopwatch in it, and says where the time goes when it starts in a browser
S=@WORK@; cd /home/user/hearthmoor; rm -rf $S/ex_m; mkdir $S/ex_m; tar --exclude=./.git --exclude=./play --exclude=./docs --exclude=./service --exclude="./builds/*/*" -cf - . | tar -C $S/ex_m -xf -
python3 $S/marks.py $S/ex_m || exit 1; cd $S/ex_m; rm -f data/world.bin data/world_map.bin; XDG_DATA_HOME=$S/home_m timeout 90 godot --headless --path . -- --test sound > /dev/null 2>&1; ls -la data/world.bin | awk '{print $5}'; mkdir -p builds/web; python3 $S/tpl.py export_presets.cfg; timeout 150 godot --headless --path . --export-release Web builds/web/index.html > $S/ex_m.log 2>&1; echo "export $?"
cd $S; ROOT=$S/ex_m/builds/web timeout 110 node webstart.js 2>&1 | grep -i "MARK\|drawing\|held\|GL \|error\|fail" | sed 's/^\([0-9]*\) says /\1 /' | cut -c1-200
