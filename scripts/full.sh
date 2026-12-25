#!/bin/bash
# full.sh : every test, on a copy of the project as it is now, in the background. Results in tests.log
S=@WORK@; rm -rf $S/snap; mkdir -p $S/snap; (cd /home/user/hearthmoor && tar cf - --exclude=./builds --exclude=./.git --exclude=./play --exclude=./assets_src --exclude=./service .) | tar xf - -C $S/snap
rm -f $S/tests.log $S/snap/data/world.bin $S/snap/data/world_map.bin
cd $S/snap; XDG_DATA_HOME=$S/home_l0 timeout 200 godot --headless --path . -- --test styles > /dev/null 2>&1
(PROJ=$S/snap setsid nohup bash $S/tests_only.sh > $S/tests.log 2>&1 < /dev/null &) > /dev/null 2>&1
