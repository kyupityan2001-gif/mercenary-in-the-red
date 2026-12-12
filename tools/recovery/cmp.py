import json,sys
sys.path.insert(0,'/tmp/tools')
import gdc2gd
a=open('/tmp/ex3/index.pck','rb');b=open('/tmp/re.pck','rb')
A={e[0]:e for e in json.load(open('/tmp/ex3/ents.json'))};B={e[0]:e for e in json.load(open('/tmp/re_ents.json'))}
def get(f,e,base=112): f.seek(e[1]+base);return f.read(e[2])
import struct
bb=open('/tmp/re.pck','rb').read(40);rbase=struct.unpack('<Q',bb[24:32])[0]
same=tok_only=diff=0
for k,e in A.items():
    if not k.endswith('.gdc'):continue
    if k not in B: print('missing',k);diff+=1;continue
    ta,ca=gdc2gd.parse(get(a,e));ta=[(t[0],t[1].replace('.svg"','.png"'),t[2]) for t in ta];tb,cb=gdc2gd.parse(get(b,B[k],rbase))
    if ta==tb and ca==cb: same+=1
    elif [t[:2] for t in ta]==[t[:2] for t in tb]: tok_only+=1;print('pos differs',k)
    else:
        diff+=1
        for i,(x,y) in enumerate(zip(ta,tb)):
            if x[:2]!=y[:2]: print('DIFF',k,i,x,y);break
        else: print('DIFF len',k,len(ta),len(tb))
print('identical',same,'tokens same/pos differ',tok_only,'different',diff)
