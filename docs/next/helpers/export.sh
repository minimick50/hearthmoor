S=/tmp/claude-0/s/547750575692/scratchpad; cd /home/user/hearthmoor
i=0; for p in "Web web/index.html" "Windows windows/Hearthmoor.exe" "Linux linux/Hearthmoor.x86_64"; do set -- $p
(rm -rf $S/ex_$1; mkdir $S/ex_$1; cp -a . $S/ex_$1/; cd $S/ex_$1; rm -rf builds/*/*; timeout 110 godot --headless --path . --export-release $1 builds/$2 > $S/ex_$1.log 2>&1; echo "exit $?" >> $S/ex_$1.log; d=$(dirname $2); rm -f /home/user/hearthmoor/builds/$d/*; cp -a builds/$d/. /home/user/hearthmoor/builds/$d/; cd $S; rm -rf ex_$1) & done; wait
for p in Web Windows Linux; do echo "$p: $(grep -cE 'ERROR|rror:' $S/ex_$p.log) errors, $(tail -1 $S/ex_$p.log)"; done; ls -la builds/*/ | grep -E "Hearth|wasm|pck"
