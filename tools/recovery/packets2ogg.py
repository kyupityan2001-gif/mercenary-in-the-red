import struct,sys,glob,os,zlib
def crc_table():
    t=[]
    for i in range(256):
        r=i<<24
        for _ in range(8): r=((r<<1)^0x04c11db7)&0xffffffff if r&0x80000000 else (r<<1)&0xffffffff
        t.append(r)
    return t
CT=crc_table()
def crc(b):
    c=0
    for x in b: c=((c<<8)&0xffffffff)^CT[((c>>24)^x)&0xff]
    return c
def page(flags,gran,serial,seq,segs,body):
    h=b'OggS'+bytes([0,flags])+struct.pack('<qIII',gran,serial,seq,0)+bytes([len(segs)])+bytes(segs)
    c=crc(h+body);h=h[:22]+struct.pack('<I',c)+h[26:];return h+body
def convert(src,dst):
    b=open(src,'rb').read();p=0
    n=struct.unpack_from('<I',b,p)[0];p+=4;pages=[]
    for _ in range(n):
        g,k=struct.unpack_from('<qI',b,p);p+=12;pk=[]
        for _ in range(k):
            l=struct.unpack_from('<I',b,p)[0];p+=4;pk.append(b[p:p+l]);p+=l
        pages.append((g,pk))
    out=bytearray();seq=0;serial=0x47444f54
    pages=[pg for pg in pages if pg[1]]
    for pi,(g,pk) in enumerate(pages):
        segs=[];body=b''
        for x in pk:
            L=len(x);segs+= [255]*(L//255)+[L%255];body+=x
        cont=False
        while segs:
            take=segs[:255];segs=segs[255:]
            blen=sum(take);chunk,body=body[:blen],body[blen:]
            flags=(1 if cont else 0)|(2 if seq==0 else 0)|(4 if (pi==len(pages)-1 and not segs) else 0)
            # granule only valid if a packet ends on this page
            gran=g if (not segs or take[-1]!=255) else -1
            out+=page(flags,gran,serial,seq,take,chunk);seq+=1
            cont= bool(take and take[-1]==255)
    open(dst,'wb').write(out)
root,dst=sys.argv[1],sys.argv[2]
for f in glob.glob(root+'/**/*.ogg.packets',recursive=True):
    o=f[:-len('.packets')];o=os.path.join(dst,os.path.relpath(o,root));os.makedirs(os.path.dirname(o),exist_ok=True)
    convert(f,o)
print('ok')
