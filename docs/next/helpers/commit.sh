#!/bin/bash
# usage: commit.sh <folder> <message>
cd "$1" || exit 1; git add -A && git commit -q -F - <<M
$2

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01E9KUeDNiWQfT4UG24UpJuy
M
git log --oneline | head -1
