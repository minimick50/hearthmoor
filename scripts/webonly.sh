#!/bin/bash
# webonly.sh : only the browser version, from the project as it is now, into $S/wo/web. For trying things out. ROOT=$S/wo/web for the other scripts.
S=@WORK@; cd /home/user/hearthmoor; rm -rf $S/wo; mkdir -p $S/wo/p $S/wo/web
tar --exclude=./.git --exclude=./play --exclude=./docs --exclude=./service --exclude="./builds/*/*" -cf - . | tar -C $S/wo/p -xf -; cd $S/wo/p; mkdir -p builds/web; python3 $S/tpl.py export_presets.cfg
XDG_DATA_HOME=$S/home_wo timeout 110 godot --headless --path . --export-release Web $S/wo/web/index.html > $S/wo/log 2>&1; grep -cE "ERROR|rror:" $S/wo/log; ls $S/wo/web | tr '\n' ' '; rm -rf $S/wo/p
