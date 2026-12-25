#!/bin/bash
# pk.sh "a,b" "c,d" : looks at models from Blender, two at once, in rk.jpg
S=@WORK@; cd /home/user/hearthmoor; rm -rf $S/rk
for l in "$@"; do (timeout 100 /opt/tools/blender/bin/python $S/peek.py $S/rk $l 2>&1 | grep "TRIS\|Error\|line \|two packs" | tail -30 | tr '\n' ' ') & done; wait 2>/dev/null; echo; python3 $S/peeksheet.py $S/rk "$(echo "$@" | tr ' ' ',')" 2>&1 | tail -1
