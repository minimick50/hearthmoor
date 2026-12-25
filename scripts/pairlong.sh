S=@WORK@; cd /home/user/hearthmoor; cp $S/pair_long.gd tests/probe.gd
export T0=$(date +%s.%N); for x in a b; do (LEVEL=40 WHO=$x XDG_DATA_HOME=$S/home_p$x NO_PROXY='*' timeout 330 godot --headless --path . -- --probe --rooms=ws://127.0.0.1:8799 > $S/pairl_$x.log 2>&1) & done
sleep 8; grep -aq "Failed to load script \"res://tests/probe.gd\"" $S/pairl_a.log && { grep -a "Parse Error" $S/pairl_a.log | head -4; pkill -P $$; }; wait
python3 - <<'P'
import json,re
S="@WORK@/"; g=lambda x:[json.loads(l.split("creatures ")[1]) for l in open(S+"pairl_%s.log"%x,errors="ignore") if "SAME" in l]
a,b=g("a"),g("b"); print(len(a),len(b))
for i,(x,y) in enumerate(zip(a,b)):
    x={k[0]:k[1:] for k in x}; y={k[0]:k[1:] for k in y}; both=set(x)&set(y); d=[(k,x[k],y[k]) for k in both if x[k]!=y[k]]
    print(i+1,"a",len(x),"b",len(y),"both",len(both),"differ",len(d),d[:3])
P
grep -ah "here \|LONGDONE" $S/pairl_?.log | sort -k2,2n | tail -8 | cut -c1-160; grep -ah "ERROR" -A2 $S/pairl_?.log | sort | uniq -c | sort -rn | head -8 | cut -c1-240
