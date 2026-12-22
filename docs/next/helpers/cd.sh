S=/tmp/claude-0/s/547750575692/scratchpad; cd /tmp/claude-0/s/547750575692/scratchpad/dev
P="${*:-walk,fight items people save build hunt,sail}"
for p in $P; do (export LP_NUM_THREADS=1; s=$(date +%s); XDG_DATA_HOME=$S/home_c_$p timeout 80 xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x720 -- --clicks $p > $S/clicks_$p.log 2>&1; echo "took $(($(date +%s)-s))s" >> $S/clicks_$p.log) & done; wait
for p in $P; do echo "== $p"; grep -E "FAIL|TOTAL|ERROR|Error|took" -A3 $S/clicks_$p.log | grep -v "still in use\|core/io/resource\|leaked\|core/object\|^--" | cut -c1-300 | awk '!a[$0]++' | head -20; done
