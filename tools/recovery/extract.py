import json,sys,os
pck,entsf,out=sys.argv[1:4]
ents=json.load(open(entsf));f=open(pck,'rb')
for name,off,size,fl in ents:
    name=name.replace('res://','')
    if '..' in name.split('/') or name.startswith('/'): print('skip',name);continue
    p=os.path.join(out,name);os.makedirs(os.path.dirname(p),exist_ok=True)
    f.seek(off+112);open(p,'wb').write(f.read(size))
print(len(ents))
