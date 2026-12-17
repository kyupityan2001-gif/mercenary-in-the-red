import csv,re,collections
rows=[l.rstrip('\n').split('\t') for l in open('/tmp/snd_cards.tsv')]
def cls(r):
  id,name,mo,dmg,hits,blk,st,ss,heal,draw,en,allt,reach,cost,tech,desc=r
  dmg,hits,blk,heal,draw,en=int(dmg),int(hits),int(blk),int(heal),int(draw),int(en)
  t=name+' '+desc
  if desc.startswith('使えない'): return 'curse'
  if any(k in t for k in ['火薬','爆','炎','火矢','焼']): 
    if dmg>0 or '火薬' in t or '爆' in t: return 'blast'
  if any(k in t for k in ['骸骨','屍','魂','冥府','死者','亡者','霊']): return 'necro'
  if any(k in t for k in ['兵器','大弩','投石機','衝車','弾を込め']) and dmg==0: return 'siege'
  if mo in ('slash','thrust','bash','shoot','rain','sweep'): return mo
  if mo=='guard': return 'guard'
  if mo=='poison' or '毒' in t: return 'poison'
  if mo=='weaken': return 'weaken'
  if any(k in t for k in ['罠','縄','動かす','入れ替わ','前へ','後ろへ']): return 'trap'
  if heal>0 or '回復' in t: return 'heal'
  if any(k in t for k in ['号令','叫','咆哮','旗','太鼓','鬨','鼓舞','声']): return 'shout'
  if desc.startswith('持続'): return 'power'
  if '【矢】を' in t: return 'quiver'
  if '受け流し' in t: return 'parry'
  if any(k in t for k in ['隠れ','回避','煙','霧']): return 'stealth'
  if any(k in t for k in ['集中','狙い']): return 'focus'
  if '挑発' in t: return 'shout'
  if 'ダメージ' in t: return 'strike'
  if 'ブロック' in t or '装甲' in t: return 'guard'
  if any(k in t for k in ['筋力','集中','気構え','得る']) or ss: return 'buff'
  if en>0 or 'エナジー' in t: return 'energy'
  if draw>0 or '引く' in t or '手札に' in t: return 'draw'
  if 'ブロック' in t or '装甲' in t: return 'guard'
  return 'misc'
out=[]
for r in rows: out.append((r,cls(r)))
if __name__=='__main__':
  c=collections.Counter(k for _,k in out);print(c)
  for k in ['misc','strike','buff']:
    print('==',k);[print(' ',r[1],r[15][:60]) for r,kk in out if kk==k][:0]
    for r,kk in [x for x in out if x[1]==k][:12]: print(' ',r[1],r[15][:70])
