#!/bin/bash
# a_art.sh <id> props a,b,c | items | chars x,y | music name   makes models, icons and music from tools/packs/<id>.py in the copy
S=/tmp/claude-0/s/547750575692/scratchpad; cd $S/w/$1 || exit 1; PY=/opt/tools/blender/bin/python; export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
case $2 in
 props) $S/slot.sh timeout 170 $PY tools/build_props.py $3 2>&1 | grep -v "INFO\|glTF\|render  \|^$" | tail -n 6;;
 items) $S/slot.sh timeout 280 $PY tools/build_items.py 0/1 new 2>&1 | grep -v "INFO\|glTF\|render  \|^$" | tail -n 6;;
 chars) $S/slot.sh timeout 170 $PY tools/build_characters.py $3 2>&1 | grep -v "INFO\|glTF\|render  \|^$" | tail -n 6;;
 music) mkdir -p $S/tmp_$1; cd tools/audio; TMPDIR=$S/tmp_$1 $S/slot.sh timeout 280 $PY tracks.py $3 $S/w/$1/assets/audio/music_$3.ogg | tail -n 2;;
esac
