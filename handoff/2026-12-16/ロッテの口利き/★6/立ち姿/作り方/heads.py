SK="#dca988"; SK2="#c08a6a"; HAIR="#e9e6df"; HL="#ffffff"; SH="#bdb8ae"
def grab(f,a,b,env):
    L=open('/tmp/epic/'+f).read().split('\n')[a-1:b]
    body='\n'.join(l for l in L if not l.strip().startswith('#'))
    return eval('('+body+'\n"")',env)
VIL=grab('vil2.py',31,54,dict(SK=SK,SK2=SK2,HAIR=HAIR,HL=HL,SH=SH))
P="#efe2d2"; IH="#16161c"; G="#8ff0d8"
ILSA_BACK=grab('ilsa2.py',6,6,dict(HAIR=IH,G=G,P=P))
ILSA=grab('ilsa2.py',38,50,dict(HAIR=IH,G=G,P=P))
ILSA_LHAND=grab('ilsa2.py',30,31,dict(HAIR=IH,G=G,P=P))
WS="#e8d0b6"; WH="#c8c4be"
WURM=grab('wurm2.py',15,26,dict(WS=WS,HAIR=WH))
WURM_COL=grab('wurm2.py',6,6,dict(WS=WS,HAIR=WH))+grab('wurm2.py',9,9,dict(WS=WS,HAIR=WH))
WURM_BELT=grab('wurm2.py',11,13,dict(WS=WS,HAIR=WH))
