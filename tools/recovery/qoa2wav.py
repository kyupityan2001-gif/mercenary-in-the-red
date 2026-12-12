import struct,sys,wave,os,json,glob
SF=[1,7,21,45,84,138,211,304,421,562,731,928,1157,1419,1715,2048]
DQT=[0.75,-0.75,2.5,-2.5,4.5,-4.5,7,-7]
def rnd(x): return -int(-x+0.5) if x<0 else int(x+0.5)
DQ=[[rnd(s*q) for q in DQT] for s in SF]
def clamp(v): return -32768 if v<-32768 else 32767 if v>32767 else v
def decode(b):
    assert b[:4]==b'qoaf';total=struct.unpack('>I',b[4:8])[0];p=8;out=[];ch=1;rate=44100
    while p<len(b) and len(out)<total*ch:
        h=struct.unpack('>Q',b[p:p+8])[0];p+=8
        ch=h>>56;rate=(h>>32)&0xffffff;fs=(h>>16)&0xffff
        lms=[]
        for c in range(ch):
            hv=struct.unpack('>Q',b[p:p+8])[0];wv=struct.unpack('>Q',b[p+8:p+16])[0];p+=16
            hist=[struct.unpack('>h',struct.pack('>H',(hv>>(48-16*i))&0xffff))[0] for i in range(4)]
            w=[struct.unpack('>h',struct.pack('>H',(wv>>(48-16*i))&0xffff))[0] for i in range(4)]
            lms.append([hist,w])
        frame=[0]*(fs*ch)
        for si in range(0,fs,20):
            for c in range(ch):
                s=struct.unpack('>Q',b[p:p+8])[0];p+=8
                sf=(s>>60)&15;hist,w=lms[c]
                for i in range(si,min(si+20,fs)):
                    q=(s>>57)&7;s=(s<<3)&0xFFFFFFFFFFFFFFFF
                    pred=(w[0]*hist[0]+w[1]*hist[1]+w[2]*hist[2]+w[3]*hist[3])>>13
                    dq=DQ[sf][q];r=clamp(pred+dq)
                    d=dq>>4
                    for k in range(4): w[k]+= -d if hist[k]<0 else d
                    hist[0],hist[1],hist[2],hist[3]=hist[1],hist[2],hist[3],r
                    frame[i*ch+c]=r
        out.extend(frame)
    return ch,rate,out[:total*ch]
root,dst=sys.argv[1],sys.argv[2]
for raw in glob.glob(root+'/**/*.wav.raw',recursive=True):
    meta=json.load(open(raw[:-4]+'.meta.json'));b=open(raw,'rb').read()
    rel=os.path.relpath(raw[:-4],root);o=os.path.join(dst,rel);os.makedirs(os.path.dirname(o),exist_ok=True)
    if meta['format']==3:
        ch,rate,s=decode(b);data=struct.pack('<%dh'%len(s),*s)
    elif meta['format']==1:
        ch=2 if meta['stereo'] else 1;rate=meta['mix_rate'];data=b
    else: print('unsupported',rel,meta);continue
    wf=wave.open(o,'wb');wf.setnchannels(ch);wf.setsampwidth(2);wf.setframerate(rate);wf.writeframes(data);wf.close()
    if meta['loop_mode']: print('LOOP',rel,meta)
print('done')
