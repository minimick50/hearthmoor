#!/bin/bash
# release.sh "message" : exports all three builds from the project, rebuilds play/ and gh-pages. Run on branch next with a clean, tested tree.
S=@WORK@; P=/home/user/hearthmoor; cd $P
python3 tools/quality.py || { echo "NOT BUILT: something has lost detail"; exit 1; }
rm -f data/world.bin data/world_map.bin; XDG_DATA_HOME=$S/home_rel timeout 90 godot --headless --path . -- --test sound 2>&1 | grep TOTAL
python3 -c "from PIL import Image; im=Image.open('data/world_map.bin'); im.load(); print('map picture', im.size)" || exit 1
python3 $S/repack.py; timeout 90 godot --headless --path . --import > $S/imp.log 2>&1
python3 tools/squeeze.py || exit 1
bash $S/export.sh | grep errors
git checkout -q HEAD -- assets/audio
for p in windows linux web; do cp LICENCES.txt README.md builds/$p/; rm -f play/hearthmoor-$p.zip; (cd builds/$p && if command -v 7z > /dev/null; then 7z a -tzip -mm=Deflate -mx=9 -mfb=258 -mpass=9 -mmt=1 $P/play/hearthmoor-$p.zip $(ls) > /dev/null; else zip -qr9 $P/play/hearthmoor-$p.zip . -x ".*"; fi) & done; wait
for p in windows linux web; do unzip -tq play/hearthmoor-$p.zip; rm -f builds/$p/README.md builds/$p/LICENCES.txt; done
