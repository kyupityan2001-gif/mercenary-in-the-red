from synth import *
def hit_flesh(rng,p):
  k='impactPunch_heavy' if p>0.5 else ('impactPunch_medium' if rng.random()<0.6 else 'impactSoft_medium')
  return mix(smp(k,rng,1.05-0.15*p)*1.6, hit_flesh_syn(rng,p)*0.5)
def hit_flesh_syn(rng,p):
  d=0.25; x=thump(d,180+60*p,60,0.05+0.05*p,0.5,rng)*0.8+lp(noise(rng,d),1200+800*p)*env(int(d*SR),0.001,0.03)*0.7
  return x
def metal_hit(rng,p,f=None):
  k='impactPlate_heavy' if p>0.5 else ('impactMetal_light' if rng.random()<0.5 else 'impactPlate_medium')
  return mix(smp(k,rng,1.1-0.2*p)*0.8, metal_hit_syn(rng,p,f)*0.6)
def metal_hit_syn(rng,p,f=None):
  f=f or rng.uniform(1800,2600)*(1-0.3*p); return mix(ring(f,0.8,0.18+0.1*p,rng=rng)*0.35,hp(noise(rng,0.05),3000)*env(int(0.05*SR),0.0005,0.006)*0.6)
def slash(rng,p,hits,wide,tech,heavy=False):
  s=S(0.9+0.12*hits); gap=0.11 if hits>1 else 0
  for h in range(hits):
    at=h*gap; pan=(-0.4 if h%2 else 0.4)*(1 if hits>1 else 0)
    w=whoosh(rng,0.16+0.06*p,900+400*rng.random(),5000+2000*rng.random(),1.0); s.add(w,at,0.7,pan)
    s.add(smp('knifeSlice',rng,1.0+0.15*rng.random()),at+0.02,0.6,pan)
    if heavy: s.add(smp('chop',rng,1.0),at+0.1,0.8,pan)
    s.add(metal_hit(rng,p),at+0.11,0.45,pan); s.add(hit_flesh(rng,p),at+0.11,0.9,pan)
  if tech or p>0.7: s.add(thump(0.6,90,38,0.18,0.4,rng),0.11,0.9)
  return s
def thrust(rng,p,hits,wide,tech):
  s=S(0.8+0.1*hits)
  for h in range(hits):
    at=h*0.1; s.add(whoosh(rng,0.09,2500,7000,2.0,a=0.7),at,0.6)
    s.add(hp(noise(rng,0.03),2500)*env(int(0.03*SR),0.0005,0.004),at+0.08,0.8)
    s.add(hit_flesh(rng,p),at+0.085,1.0); s.add(ring(rng.uniform(2800,3600),0.4,0.06,rng=rng),at+0.085,0.15)
  if tech or p>0.7: s.add(thump(0.5,110,40,0.15,0.3,rng),0.085,0.8)
  return s
def bash(rng,p,hits,wide,tech):
  s=S(0.9+0.12*hits)
  for h in range(hits):
    at=h*0.13; s.add(whoosh(rng,0.2,300,1500,0.9),at,0.5)
    s.add(thump(0.5,140+40*p,45,0.12+0.1*p,0.6,rng),at+0.17,1.0)
    s.add(lp(noise(rng,0.3),900)*env(int(0.3*SR),0.001,0.07),at+0.17,0.7); s.add(smp('impactMining',rng,0.9),at+0.17,0.8)
    s.add(crackle(rng,0.12,400)*0.8,at+0.17,0.5)
  return s
def shoot(rng,p,hits,wide,tech):
  s=S(1.0+0.1*hits); f=rng.uniform(95,140)
  s.add(pluck(f,0.6,0.994,0.6,rng)*0.6,0,0.7,-0.3)
  s.add(thump(0.15,300,120,0.03,0.4,rng),0,0.4,-0.3)
  for h in range(hits):
    at=0.04+h*0.09; s.add(whoosh(rng,0.22,3000,6500,3.0),at,0.5,-0.2+0.5*h/hits)
    s.add(mix(wood(rng.uniform(600,900),0.25,rng)*0.5,hit_flesh(rng,p*0.7)),at+0.22,0.9,0.4)
  return s
def rain(rng,p,hits,wide,tech):
  s=S(1.5); s.add(pluck(rng.uniform(90,120),0.6,0.994,0.6,rng)*0.6,0,0.6)
  for k in range(7+int(5*p)):
    at=0.1+rng.uniform(0,0.45); pan=rng.uniform(-.8,.8)
    s.add(whoosh(rng,0.18,4000,2200,3.0),at,0.25,pan); s.add(mix(wood(rng.uniform(500,1000),0.2,rng)*0.4,hit_flesh(rng,0.3)*0.5),at+0.18,0.5,pan)
  return s
def sweep(rng,p,hits,wide,tech):
  s=S(1.2); s.add(whoosh(rng,0.4,500,6000,0.8),0,0.8)
  for k,pan in enumerate((-0.7,-0.2,0.3,0.8)):
    at=0.22+k*0.05; s.add(hit_flesh(rng,p),at,0.6,pan); s.add(metal_hit(rng,p)*0.5,at,0.4,pan)
  s.add(thump(0.6,100,38,0.2,0.3,rng),0.25,0.7)
  return s
def guard(rng,p,hits,wide,tech):
  s=S(1.0); s.add(whoosh(rng,0.12,400,2000,1.0),0,0.3)
  s.add(thump(0.4,220,90,0.08,0.6,rng),0.1,0.9)
  s.add(ring(rng.uniform(380,520),1.0,0.35+0.2*p,(1,2.4,3.9,5.2),(1,.5,.3,.2),(1,.6,.4,.3),rng=rng),0.1,0.35)
  s.add(lp(noise(rng,0.08),3000)*env(int(0.08*SR),0.0005,0.012),0.1,0.6); s.add(smp('impactPlate_heavy' if p>0.4 else 'impactPlank',rng,0.95),0.1,0.9)
  if wide: 
    for k in (1,2): s.add(mix(thump(0.3,200,90,0.06,0.5,rng),ring(rng.uniform(400,520),0.6,0.2,rng=rng)*0.3),0.1+0.07*k,0.6,(-0.6,0.6)[k-1])
  if p>0.5: s.add(bell(note(587,int(rng.integers(0,5))),1.0,0.4),0.12,0.12)
  return s
def poison(rng,p,hits,wide,tech):
  s=S(1.0); s.add(lp(whoosh(rng,0.25,600,1800,1.5),2500),0,0.4)
  for k in range(6+int(6*p)):
    at=0.08+rng.uniform(0,0.5); f0=rng.uniform(300,700); d=rng.uniform(0.03,0.07); t=T(d)
    b=np.sin(2*np.pi*np.cumsum(f0*(1+t/d*1.5))/SR)*np.sin(np.pi*t/d)
    s.add(b,at,rng.uniform(.3,.6),rng.uniform(-.6,.6))
  s.add(thump(0.3,160,80,0.06,0.2,rng),0.05,0.5)
  return s
def weaken(rng,p,hits,wide,tech):
  s=S(1.1); s.add(whoosh(rng,0.5,2500,300,1.5),0,0.6)
  b=note(220,int(rng.integers(0,3))); t=T(0.8)
  x=sum(np.sin(2*np.pi*np.cumsum(f*(1-0.25*t/0.8))/SR) for f in (b,b*1.19,b*1.5))*np.exp(-t/0.3)
  s.add(lp(x,1500),0.05,0.35); s.add(thump(0.4,120,50,0.1,0.2,rng),0.05,0.6)
  return s
def shout(rng,p,hits,wide,tech):
  s=S(1.3); base=note(147,int(rng.integers(0,3)))
  for k,at in enumerate((0,0.12) if p<0.5 else (0,0.1,0.2)):
    s.add(mix(thump(0.4,160,70,0.12,0.3,rng),lp(noise(rng,0.2),2500)*env(int(0.2*SR),0.001,0.05)*0.5),at,0.8)
  s.add(chord_stab([base*2,base*2*1.26,base*3],1.0,0.35,2200+1500*p,rng),0.2 if p>=0.5 else 0.12,0.35)
  return s
def buff(rng,p,hits,wide,tech):
  s=S(1.2); b=note(294,int(rng.integers(0,3)))
  s.add(whoosh(rng,0.35,400,4000,0.8,a=0.85),0,0.35)
  for k in range(3):
    s.add(bell(note(b,k*2+int(rng.integers(0,2))),1.0,0.35),0.05+0.07*k,0.28,(-.4,0,.4)[k])
  s.add(thump(0.4,130,55,0.12,0.2,rng),0.05,0.6)
  return s
def focus(rng,p,hits,wide,tech):
  s=S(1.0); s.add(pluck(rng.uniform(140,180),0.5,0.99,0.2,rng)*0.3,0,0.4)
  t=T(0.6); f=note(880,int(rng.integers(0,5))); x=np.sin(2*np.pi*f*t)*np.minimum(t/0.25,1)*np.exp(-np.maximum(t-0.25,0)/0.12)
  s.add(x,0,0.25); s.add(bell(f*2,0.6,0.15),0.28,0.3); s.add(hp(noise(rng,0.02),4000)*env(int(0.02*SR),0.0005,0.003),0.28,0.4)
  return s
def stealth(rng,p,hits,wide,tech):
  s=S(0.9); s.add(lp(whoosh(rng,0.45,3000,500,0.7),3500),0,0.7,-0.3)
  s.add(lp(noise(rng,0.5),1200)*env(int(0.5*SR),0.08,0.12),0.05,0.4,0.3)
  s.add(bell(note(1175,int(rng.integers(0,5))),0.5,0.1),0.3,0.1)
  return s
def parry(rng,p,hits,wide,tech):
  s=S(1.0); s.add(whoosh(rng,0.12,2000,7000,2),0,0.5); s.add(metal_hit(rng,0.2,rng.uniform(2600,3200)),0.1,0.9)
  s.add(ring(rng.uniform(1300,1600),0.9,0.3,rng=rng),0.1,0.25); return s
def heal(rng,p,hits,wide,tech):
  s=S(1.4); b=note(523,int(rng.integers(0,3)))
  for k in range(4): s.add(bell(note(b,k),1.0,0.45),0.07*k,0.25,(-.3,-.1,.1,.3)[k])
  s.add(lp(whoosh(rng,0.6,800,3000,0.8),4000),0,0.25); return s
def energy(rng,p,hits,wide,tech):
  s=S(1.0); b=note(784,int(rng.integers(0,3)))
  for k,st in enumerate((0,2,4)): s.add(bell(note(b,st),0.7,0.25),0.06*k,0.3)
  s.add(whoosh(rng,0.25,1500,8000,1,a=0.8),0,0.25); return s
def draw(rng,p,hits,wide,tech,n=1):
  s=S(0.5+0.08*n)
  for k in range(max(1,n)):
    at=k*0.075; x=hp(noise(rng,0.07),1500)*env(int(0.07*SR),0.004,0.015); s.add(x,at,0.7,rng.uniform(-.3,.3))
    s.add(bp(noise(rng,0.05),300,1200)*env(int(0.05*SR),0.001,0.01),at+0.01,0.4)
  s.add(bell(note(1047,int(rng.integers(0,5))),0.5,0.12),0.04+0.075*(n-1),0.12); return s
def quiver(rng,p,hits,wide,tech):
  s=S(0.9)
  for k in range(5): s.add(wood(rng.uniform(900,1600),0.12,rng),k*0.04+rng.uniform(0,.02),0.25,rng.uniform(-.5,.5))
  s.add(draw(rng,p,1,0,0,3).L,0.15,0.6); return s
def power(rng,p,hits,wide,tech):
  s=S(1.8); b=note(98,int(rng.integers(0,3)))
  t=T(1.6); g=sum(a*np.sin(2*np.pi*b*r*t)*np.exp(-t/(0.9*dd)) for r,a,dd in ((1,1,1),(2.01,.5,.7),(2.98,.3,.5),(4.2,.2,.3)))
  s.add(g,0.0,0.5); s.add(thump(0.6,120,45,0.2,0.3,rng),0,0.8)
  s.add(whoosh(rng,0.9,300,5000,0.7,a=0.9),0,0.25)
  for k in range(3): s.add(bell(note(b*4,k*2+int(rng.integers(0,2))),1.0,0.4),0.15+0.08*k,0.15,(-.4,0,.4)[k])
  return s
def necro(rng,p,hits,wide,tech):
  s=S(1.5); b=rng.uniform(70,110); t=T(1.3)
  x=sum(np.sin(2*np.pi*b*m*t+3*np.sin(2*np.pi*5*t))*(1/m) for m in (1,1.5,2.02,3.01))*np.minimum(t/0.4,1)*np.exp(-t/0.5)
  s.add(lp(x,1800),0,0.5); s.add(lp(whoosh(rng,0.8,2000,400,1.2),3000),0,0.45,-0.2)
  for k in range(int(4+6*p)): s.add(wood(rng.uniform(1200,2200),0.08,rng)*0.6,0.35+rng.uniform(0,.4),0.35,rng.uniform(-.6,.6))
  return s
def blast(rng,p,hits,wide,tech):
  s=S(1.6); s.add(hp(noise(rng,0.04),3000)*env(int(0.04*SR),0.0005,0.008),0,0.6)
  s.add(thump(1.0,90,30,0.3+0.2*p,0.5,rng),0.02,1.0)
  s.add(lp(noise(rng,1.4),700+600*p)*env(int(1.4*SR),0.003,0.35),0.02,0.9)
  s.add(crackle(rng,1.0,300)*env(int(1.0*SR),0.01,0.3),0.05,0.5); return s
def trap(rng,p,hits,wide,tech):
  s=S(0.9); s.add(whoosh(rng,0.15,1500,4000,1.5),0,0.4)
  s.add(mix(wood(rng.uniform(250,400),0.3,rng),smp('impactWood_medium',rng,1.0)),0.12,0.9); s.add(pluck(rng.uniform(70,100),0.4,0.98,0.3,rng)*0.4,0.12,0.6)
  s.add(metal_hit(rng,0.2)*0.4,0.2,0.4); return s
def siege(rng,p,hits,wide,tech):
  s=S(1.2)
  for k in range(3): s.add(wood(rng.uniform(150,300),0.3,rng),0.1*k,0.6,(-.4,0,.4)[k])
  s.add(thump(0.5,90,40,0.15,0.3,rng),0.3,0.9); s.add(smp('impactWood_heavy',rng,0.8),0.3,1.0); s.add(metal_hit(rng,0.6)*0.5,0.3,0.4); return s
def curse(rng,p,hits,wide,tech):
  s=S(0.8); s.add(thump(0.5,90,40,0.15,0.1,rng),0,0.6); t=T(0.6)
  s.add(lp(saw(55,0.6)+saw(58,0.6),600)*np.exp(-t/0.2),0,0.3); return s
def misc(rng,p,hits,wide,tech):
  s=draw(rng,p,1,0,0,1); s2=S(0.8); s2.add(s.L,0,1); s2.add(bell(note(659,int(rng.integers(0,5))),0.7,0.25),0.06,0.3); s2.add(bell(note(659,int(rng.integers(3,8))),0.7,0.25),0.14,0.25); return s2
GEN=dict(slash=slash,thrust=thrust,bash=bash,shoot=shoot,rain=rain,sweep=sweep,guard=guard,poison=poison,weaken=weaken,shout=shout,buff=buff,strike=buff,focus=focus,stealth=stealth,parry=parry,heal=heal,energy=energy,draw=lambda *a:draw(*a),quiver=quiver,power=power,necro=necro,blast=blast,trap=trap,siege=siege,curse=curse,misc=misc)
def finish(s,tech,exhaust,rng):
  L,R=s.L,s.R
  if tech:  # 必殺技: low boom + sparkle
    s.add(thump(0.8,70,30,0.3,0.2,rng),0,0.6)
    for k in range(4): s.add(bell(note(1175,k*2),0.8,0.3),0.1+0.05*k,0.1,(-.5,-.2,.2,.5)[k])
  wl=sg.fftconvolve(s.L,IRL)[:s.n]; wr=sg.fftconvolve(s.R,IRR)[:s.n]
  L=s.L+wl*0.6; R=s.R+wr*0.6
  L=hp(L,35); R=hp(R,35)
  st=np.stack([L,R],1)
  w=int(0.08*SR); e=np.convolve((st**2).mean(1),np.ones(w)/w,'same'); rms=np.sqrt(e.max())
  st=st*(0.22/rms); st=np.tanh(st*1.1)/np.tanh(1.1)
  pk=np.abs(st).max(); st=st*min(1,0.89/pk)
  n=st.shape[0]; f=int(0.05*SR); st[-f:]*=np.linspace(1,0,f)[:,None]
  # trim tail silence
  a=np.abs(st).max(1); nzi=np.where(a>0.002)[0]; st=st[:max(nzi[-1]+int(0.03*SR),int(0.2*SR))] if len(nzi) else st
  f=min(int(0.03*SR),len(st)//4); st[-f:]*=np.linspace(1,0,f)[:,None]
  return st
