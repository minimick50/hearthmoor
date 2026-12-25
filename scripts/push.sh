#!/bin/bash
# push.sh "1.2.3" "message" : code goes to next and main. The downloads and the browser game each have a branch that is replaced every time, so old versions do not pile up.
S=@WORK@; P=/home/user/hearthmoor; V=$1; M=$2; cd $P; git checkout -q next; python3 tools/quality.py || { echo "NOT PUBLISHED: something has lost detail"; exit 1; }; $S/commit.sh $P "Hearthmoor $V: $M"
timeout 200 git push -q origin next 2>/dev/null; git fetch -q origin; git checkout -q main && git merge -q --ff-only origin/main && git merge -q --ff-only next && timeout 200 git push -q origin main 2>/dev/null; git checkout -q next
fresh() { # folder branch message : a new history of one commit every time, so nothing piles up here either
	cd $1; rm -rf .git; git init -q; git config user.name Hearthmoor; git config user.email hearthmoor@localhost; git remote add origin $(git -C $P remote get-url origin); git checkout -q --orphan r; git add -A; git commit -q -m "$3" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01E9KUeDNiWQfT4UG24UpJuy"; was=$(git ls-remote origin refs/heads/$2 | cut -f1); timeout 280 git push -q --force-with-lease=$2:$was origin HEAD:refs/heads/$2 2>&1 | grep -v "^remote\|negotiat\|acknowledg"; }
cp $P/play/*.zip $S/dl/; printf '# Downloads\n\nThe newest version of Hearthmoor: %s. This branch is replaced with every release, so older versions are not kept here.\n' "$V" > $S/dl/README.md
fresh $S/dl downloads "Hearthmoor $V"
cd $S/pages && find . -maxdepth 1 -type f ! -name .nojekyll -delete && unzip -qo $P/play/hearthmoor-web.zip && rm -f README.md; fresh $S/pages gh-pages "Hearthmoor $V (browser version)"
cd $P; git fetch -q origin; for b in next origin/next origin/main; do echo "$b $(git log -1 --format='%h %s' $b)"; done
git ls-remote origin refs/heads/downloads refs/heads/gh-pages | awk '{print substr($1,1,7), $2}'
