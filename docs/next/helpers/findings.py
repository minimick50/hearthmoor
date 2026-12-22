import json,glob,sys
want=sys.argv[1:]
for f in glob.glob("/root/.claude/projects/-home-user/5bdf9dfc-8fc4-5ba6-8a8b-9cdffc5f2133/subagents/workflows/*/journal.jsonl"):
    names={}
    for l in open(f):
        d=json.loads(l)
        if d["type"]=="started": names[d["key"]]=d.get("label")
        if d["type"]=="result":
            n=names.get(d["key"],"?")
            if want and not any(w in n for w in want): continue
            r=d["result"]; print("=====",n); print(r.get("summary",""))
            for i,x in enumerate(r.get("findings",r.get("differences",[]))):
                if "kind" in x: print(f"\n[{i+1}] {x['title']}  ({x['kind']}, impact {x['impact']}, {x['effort']}, {x['checked']}, conf {x['confidence']})\n    E: {x['evidence']}\n    S: {x['suggestion']}")
                else: print(f"\n[{i+1}] {x['title']} (impact {x['impact']}, {x['effort']})\n    WHY: {x['why_it_reads_as_a_demo']}\n    OSRS: {x['osrs']}\n    OURS: {x['ours']}\n    CHANGE: {x['change']}")
