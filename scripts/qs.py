import re,glob,sys
for q in sys.argv[1:]:
    for f in glob.glob("scripts/content/**/*.gd",recursive=True)+glob.glob("scripts/core/*.gd"):
        t=open(f).read()
        m=re.search(r'"%s": \{(?:"giver"|"name")[^\n]*'%q,t)
        if m:
            st=re.search(r'"start": "([^"]*)"',m.group(0)); nd=re.search(r'"needs": \{.*?\}(?:, "\w+": \d+)?\}|"needs": \{[^}]*\}',m.group(0)); print("##",q,f.split("content/")[-1],"|",st and st.group(1),"|",nd and nd.group(0))
        for i,l in enumerate(t.split("\n")):
            if re.search(r'offer\([^)]*"%s"'%q,l) or re.search(r'begin\("%s"'%q,l): print("   ",f.split("/")[-1],i+1,l.strip()[:230])
