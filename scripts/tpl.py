import sys,os
# points each export preset at the small engine, where there is one
T="@WORK@/engine/tpl/"; p=sys.argv[1]; s=open(p).read()
for n,f in (("Web","web_release.zip"),("Windows","windows_release.exe"),("Linux","linux_release")):
    if not os.path.exists(T+f): print("no small engine for",n); continue
    i=s.index('name="%s"'%n); s=s[:i]+s[i:].replace('custom_template/release=""','custom_template/release="%s"'%(T+f),1)
open(p,"w").write(s)
