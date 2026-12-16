import re,sys
rows=[l.rstrip('\n').split('\t') for l in open('/tmp/other_items.tsv')]
def sa(d):
    d=re.sub(r'^(並|良品|上質|名品|逸品)の鎧　','',d)
    d=re.sub(r'、?(中|重い)の?鎧は、[^、]*の系統だけ','',d)
    d=d.replace('装甲','装甲 ',1) if d.startswith('装甲') else d
    d=d.replace(' / 不利な点: ','、悪い点: ')
    d=re.sub(r'技「([^:：]+)[:：][^」]*」',r'技【\1】',d)
    d=d.replace('（★で増減）','').replace('（★で伸びる）','')
    return d
def sf(n,d):
    if d.startswith(n+': '): d=d[len(n)+2:]
    d=d.replace('（1回ごと）','')
    return d
out=[]
for k,n,d in rows:
    a=sa(d) if k=='armor' else sf(n,d)
    out.append((k,n,d,a))
for k in ('armor','fitting'):
    xs=[o for o in out if o[0]==k]
    print(k,len(xs),round(sum(len(o[2]) for o in xs)/len(xs)),round(sum(len(o[3]) for o in xs)/len(xs)))
import json; json.dump(out,open('/tmp/mk/oshort.json','w'),ensure_ascii=False)
for o in out[:3]+out[54:60]: print(o[1],'|',o[3])
