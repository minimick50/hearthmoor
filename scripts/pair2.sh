S=@WORK@; cd /home/user/hearthmoor; cp $S/pair2.gd tests/probe.gd
export T0=$(date +%s.%N); for x in a b; do (WHO=$x XDG_DATA_HOME=$S/home_p$x NO_PROXY='*' timeout 95 godot --headless --path . -- --probe --rooms=ws://127.0.0.1:8799 > $S/pair_$x.log 2>&1) & done; wait
cat $S/pair_a.log $S/pair_b.log | grep -a "^SEE" | sort -k2,2n | cut -c1-230 | grep -v "SAME"
for x in a b; do grep -a "SAME" $S/pair_$x.log | sed 's/.*SAME //' > $S/same_$x; grep -a "ERROR" -A3 $S/pair_$x.log | head -12; done; cut -c1-160 $S/same_a; cut -c1-160 $S/same_b; [ -s $S/same_a ] && cmp $S/same_a $S/same_b && echo "BOTH SEE THE SAME"; cp $S/probe_spots.gd tests/probe.gd
