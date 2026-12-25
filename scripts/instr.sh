#!/bin/bash
# instr.sh : a copy of the project ($S/ex_m) with a stopwatch round every part of a tick and round every pack, then the three walks in it
S=@WORK@; cd /home/user/hearthmoor; for d in scripts tests data; do rm -rf $S/ex_m/$d; cp -r $d $S/ex_m/$d; done; cp project.godot $S/ex_m/
python3 - <<'P'
S="@WORK@/"
f=S+"ex_m/scripts/world/world.gd"; s=open(f).read()
i=s.index("func tick(spread := false) -> void:\n"); j=s.index("func _process(delta: float) -> void:",i)
body=s[i:j].split("\n"); out=[body[0],"	var T := Time.get_ticks_usec(); tick_parts.clear()"]; block=[]
def flush():
    global block
    if not block: return
    nm=block[0].strip()[:26].replace('"',"'"); out.extend(block); out.append('	tick_parts["%s"] = (Time.get_ticks_usec() - T) / 1000.0; T = Time.get_ticks_usec()'%nm); block=[]
for l in body[1:]:
    if not l.strip(): continue
    if l.startswith("	") and not l.startswith("		") and not l.strip().startswith("else"): flush()
    block.append(l)
flush(); s=s.replace("func rest() -> void: if not _rest.is_empty(): _rest.pop_front().call()","func rest() -> void:\n	if _rest.is_empty(): return\n	var c: Callable = _rest.pop_front(); var a := Time.get_ticks_usec(); c.call(); var b := (Time.get_ticks_usec() - a) / 1000.0; if b > 3.0: print(\"PACK REST-%s %.1f ms at tick %d, %s\" % [\"crowd\" if _rest.size() == 1 else \"packs\" if _rest.size() == 2 else \"upkeep\", b, Game.ticks, player.tile])"); i=s.index("func tick(spread := false) -> void:\n"); j=s.index("func _process(delta: float) -> void:",i); s=s[:i]+"var tick_parts := {}\n"+"\n".join(out)+"\n\n"+s[j:]; s=s.replace("not job[0].is_queued_for_deletion(): job[1].call()","not job[0].is_queued_for_deletion(): var a := Time.get_ticks_usec(); job[1].call(); var b := (Time.get_ticks_usec() - a) / 1000.0; if b > 2.5 and Game.ticks > 0: print(\"JOB %.1f ms %s at %s\" % [b, str(job[1]).left(60), player.tile])"); open(f,"w").write(s)
f=S+"ex_m/scripts/core/packs.gd"; s=open(f).read()
s=s.replace("static func tick() -> void: for p in all: p.tick()","static func tick() -> void: for p in all: var a := Time.get_ticks_usec(); p.tick(); var b := (Time.get_ticks_usec() - a) / 1000.0; if b > 1.5: print(\"PACK %s %.1f ms at tick %d, %s\" % [p.id, b, Game.ticks, Game.player.tile])"); open(f,"w").write(s)
P
PROJ=$S/ex_m T=${T:-240} bash $S/walk_t.sh; grep -ah "^PACK" $S/walk_?.log | awk '{print $2}' | sort | uniq -c; grep -ah "^PACK" $S/walk_?.log | sort -k3 -n -r | head -8
grep -ah "^JOB" $S/walk_?.log | wc -l; grep -ah "^JOB" $S/walk_?.log | sort -k2 -n -r | head -12
