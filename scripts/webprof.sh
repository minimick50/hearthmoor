#!/bin/bash
# webprof.sh : exports the project with the engine that kept its function names ($S/ex_p), and says what the browser is busy with while standing in the town square
S=@WORK@; cd /home/user/hearthmoor
if [ "$1" != "same" ]; then rm -rf $S/ex_p; mkdir $S/ex_p; tar --exclude=./.git --exclude=./play --exclude=./docs --exclude=./service --exclude="./builds/*/*" -cf - . | tar -C $S/ex_p -xf -
cd $S/ex_p; XDG_DATA_HOME=$S/home_m timeout 90 godot --headless --path . -- --test sound > /dev/null 2>&1; mkdir -p builds/web; python3 $S/tpl.py export_presets.cfg; sed -i 's#engine/tpl/web_release.zip#engine/tpl/web_prof.zip#' export_presets.cfg; timeout 150 godot --headless --path . --export-release Web builds/web/index.html > $S/ex_p.log 2>&1; echo "export $?"; fi
cd $S; ROOT=$S/ex_p/builds/web timeout 170 node webprof.js
