#!/bin/bash
# release.sh "message" : exports all three builds from the project, rebuilds play/ and gh-pages. Run on branch next with a clean, tested tree.
S=/tmp/claude-0/s/547750575692/scratchpad; P=/home/user/hearthmoor; cd $P
bash $S/export.sh | grep errors
for p in windows linux web; do cp LICENCES.txt README.md builds/$p/; rm -f play/hearthmoor-$p.zip; (cd builds/$p && zip -qr9 $P/play/hearthmoor-$p.zip . -x ".*") & done; wait
for p in windows linux web; do unzip -tq play/hearthmoor-$p.zip; rm -f builds/$p/README.md builds/$p/LICENCES.txt; done; cp play/*.zip /home/user/downloads/
