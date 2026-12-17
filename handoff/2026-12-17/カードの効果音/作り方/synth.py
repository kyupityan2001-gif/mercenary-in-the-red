import numpy as np, scipy.signal as sg, zlib
SR=44100
def T(d): return np.arange(int(d*SR))/SR
def pad(x,n): return np.pad(x,(0,max(0,n-len(x))))[:n]
class S:
  def __init__(s,dur): s.n=int(dur*SR); s.L=np.zeros(s.n); s.R=np.zeros(s.n)
  def add(s,x,at=0.0,g=1.0,pan=0.0):
    i=int(at*SR); 
    if i>=s.n: return
    x=x[:s.n-i]*g; l=np.cos((pan+1)*np.pi/4); r=np.sin((pan+1)*np.pi/4)
    s.L[i:i+len(x)]+=x*l*1.414; s.R[i:i+len(x)]+=x*r*1.414
def env(n,a=0.002,d=0.2,curve=1.0):
  t=np.arange(n)/SR; e=np.minimum(t/max(a,1e-4),1.0)*np.exp(-np.maximum(t-a,0)/d)
  return e**curve
def noise(rng,d): return rng.standard_normal(int(d*SR))
def bp(x,lo,hi,o=2): return sg.sosfilt(sg.butter(o,[lo,min(hi,SR/2-100)],'band',fs=SR,output='sos'),x)
def lp(x,f,o=2): return sg.sosfilt(sg.butter(o,min(f,SR/2-100),'low',fs=SR,output='sos'),x)
def hp(x,f,o=2): return sg.sosfilt(sg.butter(o,f,'high',fs=SR,output='sos'),x)
def sweep_bp(x,f0,f1,q=1.5,curve=1.0):
  n=len(x); out=np.zeros(n); B=512; zi=None
  for i in range(0,n,B):
    u=(i/n)**curve; f=f0*(f1/f0)**u; lo=f/ (1+0.5/q); hi=f*(1+0.5/q)
    sos=sg.butter(2,[max(lo,30),min(hi,SR/2-200)],'band',fs=SR,output='sos')
    if zi is None: zi=np.zeros((sos.shape[0],2))
    out[i:i+B],zi=sg.sosfilt(sos,x[i:i+B],zi=zi)
  return out
def nz(x): m=np.max(np.abs(x)); return x/m if m>0 else x
# ---- primitives
def whoosh(rng,d,f0,f1,q=1.2,a=None):
  x=sweep_bp(noise(rng,d),f0,f1,q); n=len(x); t=np.arange(n)/n
  e=np.sin(np.pi*np.clip(t,0,1))**1.5 if a is None else np.minimum(t/a,1)*np.exp(-(t-a).clip(0)*6)
  return nz(x*e)
def thump(d,f0,f1,dec,click=0.3,rng=None):
  t=T(d); f=f1+(f0-f1)*np.exp(-t*30); ph=2*np.pi*np.cumsum(f)/SR
  x=np.sin(ph)*np.exp(-t/dec)
  if rng is not None: x+=click*hp(noise(rng,d),2000)*np.exp(-t/0.004)
  return x
def ring(freq,d,dec,ratios=(1,2.76,5.40,8.93),amps=(1,.6,.35,.2),decs=(1,.7,.45,.3),rng=None):
  t=T(d); x=np.zeros(len(t))
  for r,a,dd in zip(ratios,amps,decs):
    ph=rng.uniform(0,6.28) if rng is not None else 0
    x+=a*np.sin(2*np.pi*freq*r*t+ph)*np.exp(-t/(dec*dd))
  return x*np.minimum(t/0.001,1)
def bell(freq,d,dec): return ring(freq,d,dec,(1,2.0,3.0,4.2,5.4),(1,.5,.3,.2,.12),(1,.6,.4,.3,.2))
def pluck(freq,d,damp=0.996,bright=0.5,rng=None):
  N=int(SR/freq); x=np.zeros(int(d*SR)); x[:N]=lp(rng.uniform(-1,1,N),2000+bright*8000)
  a=np.zeros(N+2); a[0]=1; a[N]=-damp/2; a[N+1]=-damp/2
  return sg.lfilter([1],a,x)
def saw(freq,d):
  t=T(d); return 2*((freq*t)%1)-1
def chord_stab(freqs,d,dec,cut=2500,rng=None):
  x=sum(saw(f*(1+rng.uniform(-.004,.004)),d) for f in freqs for _ in range(2))
  t=T(d); x=lp(x,cut)*np.minimum(t/0.01,1)*np.exp(-t/dec); return x
def crackle(rng,d,dens=200):
  x=np.zeros(int(d*SR)); k=rng.integers(0,len(x),int(dens*d)); x[k]=rng.uniform(-1,1,len(k)); return hp(x,1500)
def wood(freq,d,rng):
  return bp(noise(rng,d),freq*0.9,freq*1.1,2)*np.exp(-T(d)/0.03)*8+ring(freq,d,0.04,(1,2.3,3.9),(1,.4,.2),(1,.6,.4))*0.6
# reverb IR
_rng=np.random.default_rng(1)
def mk_ir(d,dec,seed):
  r=np.random.default_rng(seed); t=T(d); x=r.standard_normal(len(t))*np.exp(-t/dec); return lp(x,5000)*0.02
IRL=mk_ir(1.2,0.25,1); IRR=mk_ir(1.2,0.25,2)
PENTA=[0,2,4,7,9]
def note(base,step): o,i=divmod(step,5); return base*2**((12*o+PENTA[i])/12)
def mix(*xs):
  n=max(len(x) for x in xs); return sum(pad(x,n) for x in xs)
import glob,os
from scipy.io import wavfile as _wf
REC={}
for f in glob.glob('/tmp/snd/rec/*.wav'):
  sr,x=_wf.read(f); REC[os.path.basename(f)[:-4]]=x.astype(np.float32)/32768
def smp(prefix,rng,pitch=1.0,var=0.06):
  ks=sorted(k for k in REC if k.startswith(prefix)); x=REC[ks[int(rng.integers(0,len(ks)))]]
  pt=pitch*(1+rng.uniform(-var,var)); n=int(len(x)/pt); return np.interp(np.arange(n)*pt,np.arange(len(x)),x)
