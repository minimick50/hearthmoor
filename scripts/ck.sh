#!/bin/bash
for q in "$@"; do case $q in packs:*) ;; *) grep -q "^func test_${q%%:*}\b" ${PROJ:-/home/user/hearthmoor}/tests/run_tests.gd || { echo "NO SUITE CALLED $q"; exit 1; };; esac; done
# ck.sh suite suite ...: compile first, and only run the suites (side by side) if it is clean
S=@WORK@; cd /home/user/hearthmoor
bad=$(bash $S/chkh.sh | head -${LINES_MAX:-8}); if [ -n "$bad" ]; then echo "$bad"; exit 1; fi
bad=$(timeout 30 godot --headless --path . --check-only --script res://tests/run_tests.gd 2>&1 | grep -a "Parse Error" -A1 | head -8); if [ -n "$bad" ]; then echo "$bad"; exit 1; fi
for t in "$@"; do (bash $S/one.sh suite $t 2>&1 | cut -c1-420) & done; wait
