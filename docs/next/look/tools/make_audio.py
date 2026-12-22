"""Synthesises every sound effect and music loop, plus the stone panel texture. Needs numpy, pillow and ffmpeg."""
import numpy as np, subprocess, os, wave
ROOT=os.path.join(os.path.dirname(os.path.abspath(__file__)),".."); A=ROOT+"/assets/audio"; SR=22050; R=np.random.default_rng(4)
def save(n,x,g=.7):
    x=np.asarray(x); x=x/max(1e-6,np.abs(x).max())*g; w=f"/tmp/{n}.wav"
    with wave.open(w,"wb") as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((x*32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg","-y","-loglevel","error","-i",w,"-c:a","libvorbis","-q:a","3",f"{A}/{n}.ogg"],check=True); os.remove(w)
def t(d): return np.arange(int(SR*d))/SR
def env(d,k): return np.exp(-t(d)*k)
def noise(d): return R.uniform(-1,1,int(SR*d))
def lp(x,k): y=np.convolve(x,np.ones(k)/k,"same"); return y
def tone(f,d,k=6,h=(1,.4,.2)): return sum(a*np.sin(2*np.pi*f*(i+1)*t(d)) for i,a in enumerate(h))*env(d,k)
def sweep(a,b,d,k=5): f=np.linspace(a,b,int(SR*d)); return np.sin(2*np.pi*np.cumsum(f)/SR)*env(d,k)
def seq(ns,k=5,gap=.1,d=.4,h=(1,.4,.2)):
    out=np.zeros(int(SR*(gap*len(ns)+d+.05)))
    for i,n in enumerate(ns):
        x=tone(n,d,k,h); s=int(i*gap*SR); out[s:s+len(x)]+=x
    return out
def add(*xs): 
    n=max(map(len,xs)); o=np.zeros(n)
    for x in xs: o[:len(x)]+=x
    return o
S=dict(chop=add(lp(noise(.18),6)*env(.18,28),tone(140,.18,24)), mine=add(tone(1900,.25,18,(1,.5,.6)),noise(.05)*env(.05,60)*.5), hit=add(lp(noise(.15),10)*env(.15,25)*2,sweep(220,80,.15,18)),
 block=add(tone(700,.14,28,(1,.8,.5)),noise(.04)*.4), hurt=sweep(320,130,.22,9), death=sweep(260,50,.7,3), splash=lp(noise(.45),5)*env(.45,8), cook=lp(noise(.7),2)*env(.7,3)*.6, fire=lp(noise(.8),9)*(.6+.4*np.sin(40*t(.8)))*env(.8,2.5),
 smith=add(tone(980,.4,9,(1,.7,.6,.3)),tone(1480,.3,12)), click=tone(900,.04,60), pickup=sweep(500,800,.09,14), coins=seq([2100,2500,2300],22,.05,.15), eat=add(lp(noise(.1),8)*env(.1,20),np.concatenate([np.zeros(int(.13*SR)),lp(noise(.1),8)*env(.1,20)])),
 drink=seq([300,360,430],12,.09,.14,(1,.2)), bow=sweep(700,180,.16,14), arrow=noise(.1)*env(.1,40), magic=add(sweep(400,1300,.45,5),sweep(600,1900,.45,6)*.5), splashspell=sweep(900,300,.3,7), prayer=seq([523,659,784],4,.07,.6,(1,.2)), prayer_off=seq([784,523],5,.08,.4,(1,.2)),
 bury=lp(noise(.3),16)*env(.3,10), teleport=add(sweep(200,1600,1.0,2),sweep(300,2400,1.0,2.4)*.4), level=seq([523,659,784,1047,784,1047,1319],4,.13,.8), quest=seq([392,523,659,784,659,784,1047,1319],3.2,.17,1.1), door=lp(noise(.25),12)*env(.25,12), craft=lp(noise(.12),4)*env(.12,22), jump=sweep(250,520,.16,8), steal=sweep(900,1200,.08,18), stun=seq([300,240,300,240],10,.07,.12), rake=lp(noise(.25),7)*env(.25,9))
for n,x in S.items(): save("sfx_"+n,x,.55)
NOTE={n:i for i,n in enumerate("C C# D D# E F F# G G# A A# B".split())}
def hz(s): return 440*2**((NOTE[s[:-1]]+12*(int(s[-1])+1)-69)/12)
def pluck(f,d): x=sum(np.sin(2*np.pi*f*k*t(d))*a*np.exp(-t(d)*(2.5+k)) for k,a in((1,1),(2,.5),(3,.28),(4,.12))); return x
def flute(f,d): e=np.minimum(1,t(d)*14)*np.minimum(1,(d-t(d))*10); v=1+.004*np.sin(2*np.pi*5*t(d)); return (np.sin(2*np.pi*f*t(d)*v)+.25*np.sin(4*np.pi*f*t(d)))*e*.8
def track(name,bpm,mel,chords,lead=flute,loops=1):
    b=60/bpm; L=int(SR*b*len(chords)*4); out=np.zeros(L+SR*3)
    p=0
    for s in mel.split():
        n,d=s.split(":"); d=float(d)
        if n!="R": x=lead(hz(n),d*b*.98)*.5; i=int(p*b*SR); out[i:i+len(x)]+=x
        p+=d
    assert abs(p-len(chords)*4)<1e-6,(name,p,len(chords)*4)
    for c,ch in enumerate(chords):
        ns=[hz(x) for x in ch.split()]
        for k in range(8):
            x=pluck(ns[[0,1,2,1,0,2,1,2][k]%len(ns)],1.4)*.3; i=int((c*4+k*.5)*b*SR); out[i:i+len(x)]+=x
        x=pluck(ns[0]/2,2.4)*.45; i=int(c*4*b*SR); out[i:i+len(x)]+=x
    out[:len(out)-L]+=out[L:]; out=out[:L]; d=int(SR*.21); wet=out.copy(); wet+=np.roll(out,d)*.25+np.roll(out,2*d)*.12; save("music_"+name,wet,.5)
C,G,Am,F,Dm,Em,D,Bm="C3 G3 E4","G2 D3 B3","A2 E3 C4","F2 C3 A3","D3 A3 F4","E3 B3 G4","D3 A3 F#4","B2 F#3 D4"
track("town",104,"E4:1 G4:1 C5:1.5 B4:.5 A4:1 G4:1 E4:2 F4:1 A4:1 C5:1 D5:1 B4:3 R:1 E5:1.5 D5:.5 C5:1 G4:1 A4:1 B4:1 C5:2 A4:1 F4:1 G4:1 B4:1 C5:3 R:1 "
 "C5:1 D5:1 E5:2 D5:1 B4:1 G4:2 A4:1 C5:1 E5:1 D5:1 C5:1 B4:1 A4:2 F4:1 G4:1 A4:1 C5:1 G4:2 E4:2 D4:1 F4:1 A4:1 B4:1 C5:3 R:1",[C,Am,F,G,C,Am,F,C,C,G,Am,Am,F,C,Dm,C])
track("wilds",84,"D4:2 F4:1 A4:1 G4:3 E4:1 F4:2 D4:1 C4:1 D4:4 A4:2 C5:1 D5:1 C5:2 A4:2 G4:1 F4:1 E4:1 G4:1 A4:4 D5:2 C5:1 A4:1 F4:3 G4:1 A4:1 G4:1 F4:1 E4:1 D4:3 R:1",[Dm,"C3 G3 E4","A#2 F3 D4",Dm,Dm,F,"C3 G3 E4","A2 E3 C4","A#2 F3 D4",F,"A2 E3 C#4",Dm])
track("depths",60,"E3:3 F3:1 E3:4 B3:2 A3:2 G3:3 F#3:1 E3:4 C4:2 B3:2 A#3:3 A3:1 B3:4",["E2 B2 G3","E2 A#2 G3","C3 G3 D#4","E2 B2 G3","E2 B2 G3","C3 F#3 A3","E2 A#2 E3","B2 F#3 D#4"])
R2=np.random.default_rng(11)
def noise2(d): return R2.uniform(-1,1,int(SR*d))
saw=np.concatenate([lp(noise2(.17),3)*np.hanning(int(SR*.17))*(.75+.25*np.sign(np.sin(2*np.pi*f*t(.17)))) for f in(95,120,95,120)])
MORE=dict(saw=saw, trap=add(lp(noise2(.09),4)*env(.09,45)*1.6,tone(260,.16,30,(1,.6,.4)),np.concatenate([np.zeros(int(.07*SR)),tone(180,.12,32)])),
 wind=lp(noise2(1.6),14)*np.sin(np.linspace(0,np.pi,int(SR*1.6)))**2, bell=add(tone(880,1.1,3.2,(1,.0,.55,.3)),np.concatenate([np.zeros(int(.32*SR)),tone(880,1.1,3.2,(1,.0,.55,.3))*.8])))
for n,x in MORE.items(): save("sfx_"+n,x,.55)
track("sea",96,"D4:1 F#4:1 A4:2 B4:1 A4:1 F#4:2 G4:1 B4:1 D5:2 C#5:1 B4:1 A4:2 D5:1.5 C#5:.5 B4:1 A4:1 G4:1 F#4:1 E4:2 F#4:1 A4:1 G4:1 E4:1 D4:3 R:1 "
 "F#5:1.5 E5:.5 D5:1 A4:1 B4:1 D5:1 A4:2 G4:1 B4:1 E5:1 D5:1 C#5:3 R:1 D5:1 C#5:1 B4:1 F#4:1 G4:1 A4:1 B4:2 A4:1 F#4:1 E4:1 C#4:1 D4:3 R:1",[D,D,G,"A2 E3 C#4",D,"E3 B3 G4","A2 E3 C#4",D,D,G,Em,"A2 E3 C#4",Bm,G,"A2 E3 C#4",D])
from PIL import Image
n=128; x=R.normal(0,1,(n,n))
def blur(x,k):
    for _ in range(k): x=(x+np.roll(x,1,0)+np.roll(x,-1,0)+np.roll(x,1,1)+np.roll(x,-1,1))/5
    return x/x.std()
v=blur(x,3)*3+blur(R.normal(0,1,(n,n)),30)*5
def tex(rgb,name,k=1): Image.fromarray(np.clip(np.array(rgb)+v[...,None]*k,0,255).astype("uint8")).save(f"{ROOT}/assets/ui/{name}.png")
tex((73,64,52),"stone"); tex((196,178,136),"parchment",1.4); tex((48,42,34),"dark",.7)
print("audio done",len(S))
