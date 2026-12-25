# Opens the browser version in WebKit and takes pictures. python3 wk.py ROOT OUT "seconds,seconds" [js to run first]
import json, subprocess, sys, time, threading, urllib.request, base64, http.server, functools, os, glob, random
ROOT, OUT, AT = sys.argv[1], sys.argv[2], [float(x) for x in sys.argv[3].split(",")]
port = random.randint(20000, 40000)
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
srv = http.server.ThreadingHTTPServer(("127.0.0.1", port), functools.partial(H, directory=ROOT)); threading.Thread(target=srv.serve_forever, daemon=True).start()
env = {k: v for k, v in os.environ.items() if "proxy" not in k.lower()}; env.update(WEBKIT_DISABLE_SANDBOX_THIS_IS_DANGEROUS="1", LIBGL_ALWAYS_SOFTWARE="1", GDK_BACKEND="x11")
d = subprocess.Popen(["dbus-run-session", "xvfb-run", "-a", "-s", "-screen 0 1100x800x24 +extension GLX", "WebKitWebDriver", "--port=%d" % (port + 1)], env=env, stdout=subprocess.DEVNULL, stderr=open(OUT + ".err", "w"))
def call(m, p, b=None, t=60):
    r = urllib.request.Request("http://127.0.0.1:%d%s" % (port + 1, p), method=m, data=json.dumps(b).encode() if b is not None else None, headers={"Content-Type": "application/json"})
    return json.load(urllib.request.build_opener(urllib.request.ProxyHandler({})).open(r, timeout=t))["value"]
for i in range(40):
    try: call("GET", "/status", t=2); break
    except Exception: time.sleep(.5)
mb = sorted(glob.glob("/usr/lib/x86_64-linux-gnu/webkit2gtk-*/MiniBrowser"))[-1]
s = call("POST", "/session", {"capabilities": {"alwaysMatch": {"webkitgtk:browserOptions": {"binary": mb, "args": ["--automation"]}}}}); q = "/session/" + s["sessionId"]
try:
    call("POST", q + "/window/rect", {"width": 1000, "height": 720}); t0 = time.time(); call("POST", q + "/timeouts", {"pageLoad": 60000, "script": 30000})
    run = lambda j: call("POST", q + "/execute/sync", {"script": j, "args": []})
    call("POST", q + "/url", {"url": "http://127.0.0.1:%d/index.html" % port})
    print("agent", run("return navigator.userAgent")); print("gl", run("const g=document.createElement('canvas').getContext('webgl2'); if(!g) return 'none'; const e=g.getExtension('WEBGL_debug_renderer_info'); return [g.getParameter(g.VERSION), e&&g.getParameter(e.UNMASKED_RENDERER_WEBGL), g.getSupportedExtensions().join(' ')].join(' | ')"))
    for i, a in enumerate(AT):
        time.sleep(max(0, a - (time.time() - t0)))
        open("%s_%d.png" % (OUT, i), "wb").write(base64.b64decode(call("GET", q + "/screenshot"))); print(a, run("return [String(window.hearthmoorWaiting), !!document.getElementById('load'), innerWidth, innerHeight, (document.getElementById('msg')||{}).textContent].join(' ')"))
        if i == 0:
            w, h = run("return [innerWidth, innerHeight]")
            call("POST", q + "/actions", {"actions": [{"type": "pointer", "id": "m", "actions": [{"type": "pointerMove", "x": 240, "y": 479}, {"type": "pointerDown", "button": 0}, {"type": "pause", "duration": 90}, {"type": "pointerUp", "button": 0}]}]})
finally:
    try: call("DELETE", q, t=5)
    except Exception: pass
    d.terminate(); srv.shutdown()
