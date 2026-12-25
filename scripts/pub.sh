#!/bin/bash
# (setsid nohup bash pub.sh version "words" > pub.out 2>&1 < /dev/null &) : takes over two minutes, so run it like that and read pub.out. If it was cut off before the page went up, PART=rest does what was left.
# pub.sh version "words" : publishes what rel.sh built, waits for the live page, and brings the toolbox branch up to date
S=@WORK@; cd /home/user/hearthmoor
if [ "$PART" = rest ]; then (cd $S/pages; timeout 280 git push -q --force-with-lease=gh-pages:$(git ls-remote origin refs/heads/gh-pages | cut -f1) origin HEAD:refs/heads/gh-pages 2>&1 | grep -v "^remote" | cut -c1-200)
else timeout 290 bash $S/push.sh "$1" "$2" > $S/push.log 2>&1; tail -3 $S/push.log | cut -c1-150; fi
a=x; for i in 1 2 3 4 5 6 7 8; do a=$(curl -s --max-time 60 https://minimick50.github.io/hearthmoor/index.pck | sha256sum | cut -c1-16); b=$(sha256sum builds/web/index.pck | cut -c1-16); [ "$a" = "$b" ] && break; sleep 20; done; echo "live $a, mine $b"
for f in index.wasm index.html; do echo "$f $(curl -s --max-time 60 https://minimick50.github.io/hearthmoor/$f | sha256sum | cut -c1-12) $(sha256sum builds/web/$f | cut -c1-12)"; done
cd $S/toolbox; for f in scripts/*; do n=$(basename $f); [ -f $S/$n ] && sed "s#$S#@WORK@#g" $S/$n > $f; done
for f in ${NEW:-}; do sed "s#$S#@WORK@#g" $S/$f > scripts/$f; done
for f in linux_release windows_release.exe web_release.zip; do [ $S/engine/tpl/$f -nt engine/$f.xz ] && xz -9 -T2 -kc $S/engine/tpl/$f > engine/$f.xz; done
git add -A; git commit -q --amend --no-edit; timeout 200 git push -q --force-with-lease origin HEAD:refs/heads/toolbox 2>/dev/null; echo "toolbox $(git rev-parse HEAD | cut -c1-10) $(git ls-remote origin toolbox | cut -c1-10)"
cd /home/user/hearthmoor; git status --short | head -4; git log --oneline -1; date -u +%T
