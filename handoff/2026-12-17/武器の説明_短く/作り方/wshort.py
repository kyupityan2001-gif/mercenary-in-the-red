import re,csv
KT=["守りなしの敵に ＋2","【動かされた】敵に ＋2","自分が列のいちばん後ろなら ＋2（最初の 1発だけ）","装甲かブロックが残る敵に ＋2","柵・罠・火薬樽が場にあれば ＋2","【背後】なら ＋2","先頭なら、ブロックのカードのブロック ＋2"]
def short(d):
    d=re.sub(r'^(並|良品|上質|名品|逸品)の武器　','',d)
    for k in KT: d=d.replace('、得意: '+k,'')
    d=re.sub(r'、?(盾|槍|弓|ならず者|工兵)の系統だけが持てる','',d)
    d=d.replace('（★で伸びる）','')
    d=re.sub(r'段 (\d): ([^、]+)、持ち主が自分の攻撃でとどめを刺すたび、血 ＋1・持ち主の最大 HP −(\d+)（精鋭・ボスは血が 2倍）。吸われた最大 HP は戻らない、',lambda m:f'【呪い】段{m.group(1)}「{m.group(2)}」 とどめのたびに 最大HP −{m.group(3)}、',d)
    d=re.sub(r'(剣|槍|弓|斧|槌|短剣|盾): (ダメージ|ブロック)＋',r'【\1】 \2 ＋',d)
    d=d.replace(' / 不利な点: ','、悪い点: ')
    m=re.search(r'【(剣|槍|弓|斧|槌|短剣|盾)】 (ダメージ|ブロック) ＋\d+',d)
    if not m: return [d]
    rest=(d[:m.start()]+d[m.end():]).strip('、').replace('、、','、')
    return [m.group(0)]+([rest] if rest else [])
rows=[l.rstrip('\n').split('\t') for l in open('/tmp/weapons.tsv')]
seen=set(); out=[]
for id_,name,sh,desc in rows:
    s=short(desc.replace(' / ','、'))
    key=(name,desc)
    if key in seen: continue
    seen.add(key)
    out.append((name,desc,s))
import json; json.dump(out,open('/tmp/mk/wshort.json','w'),ensure_ascii=False)
bl=sum(len(o[1]) for o in out)/len(out); al=sum(len(''.join(o[2])) for o in out)/len(out)
print(len(out),round(bl),round(al))
for o in out[:6]+[x for x in out if '呪い' in ''.join(x[2])][:2]+[x for x in out if x[0] in('首狩りの大斧','血塗れの短剣','落ちぬ旗','城大工の大槌')]:
    print(o[0],'|',' / '.join(o[2]))
