#!/bin/bash
# push.sh "message" : commits next, merges into main, pushes both and the browser build
S=/tmp/claude-0/s/547750575692/scratchpad; P=/home/user/hearthmoor; cd $P; git checkout -q next; $S/commit.sh $P "$1"
timeout 100 git push -q origin next && git fetch -q origin main && git checkout -q main && git merge -q --ff-only origin/main && git merge -q --ff-only next && timeout 100 git push -q origin main; git checkout -q next; git fetch -q; git rev-parse --short next origin/next origin/main
cd $S/pages && git fetch -q origin gh-pages && git reset -q --hard origin/gh-pages && find . -maxdepth 1 -type f ! -name .nojekyll -delete && unzip -qo $P/play/hearthmoor-web.zip && rm -f README.md && $S/commit.sh $S/pages "$1 (browser version)" && timeout 100 git push -q origin gh-pages; git fetch -q; git rev-parse --short HEAD origin/gh-pages
