import sys,os,zlib,numpy as np,subprocess
from multiprocessing import Pool
from scipy.io import wavfile
from classify import out
from gen import *
OUT='/tmp/snd/out'; os.makedirs(OUT+'/wav',exist_ok=True)
def one(item):
  r,k=item; id=r[0]; dmg,hits,blk,drw=int(r[3]),int(r[4]),int(r[5]),int(r[9]); tech=r[14]=='true'; cost=int(r[13]) if r[13].lstrip('-').isdigit() else 1
  rng=np.random.default_rng(zlib.crc32(id.encode()))
  p=float(np.clip(max(dmg*max(hits,1)/24, blk/20, max(cost,0)/3*0.6),0,1)); h=int(np.clip(hits,1,5)); wide=r[11]=='true'
  if k=='draw': s=draw(rng,p,h,wide,tech,int(np.clip(drw,1,5)))
  elif k=='slash': s=slash(rng,p,h,wide,tech,heavy=id.startswith('ax') or '斧' in r[1] or '割' in r[1])
  else: s=GEN[k](rng,p,h,wide,tech)
  st=finish(s,tech,'廃棄' in r[15],rng)
  wavfile.write(f'{OUT}/wav/{id}.wav',SR,(st*32767).astype(np.int16)); return id
if __name__=='__main__':
  items=out if len(sys.argv)<2 else [x for x in out if x[0][0] in sys.argv[1:]]
  with Pool(4) as pl: pl.map(one,items,chunksize=8)
  print(len(items))
