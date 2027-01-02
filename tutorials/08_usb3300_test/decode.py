import csv,sys,pathlib,itertools
names='sample trigger tick resetn own state line term xcvr op dp stp nxt dir result data'.split()
for f in sys.argv[1:]:
 p=pathlib.Path(f)
 with p.open(encoding='utf-8-sig') as src:
  rows=csv.reader(src); hdr=next(rows); print(p,hdr)
  assert len(hdr)==4
  out=[]
  for row in rows:
   if not row or not row[0].isdigit():continue
   word=int(row[-1],16)
   assert word<2**52
   r=[int(row[0]),int(row[2])]+[(word>>bit)&((1<<width)-1) for bit,width in [(32,20),(31,1),(30,1),(27,3),(25,2),(24,1),(22,2),(20,2),(19,1),(18,1),(17,1),(16,1),(8,8),(0,8)]]
   out.append(r)
 assert len(out)==8192
 assert all(not a[3] or not b[3] or (b[2]-a[2])%1048576==1 for a,b in zip(out,out[1:]))
 with p.with_suffix('.decoded.csv').open('w') as dst:
  w=csv.writer(dst);w.writerow(names[:14]+['pad_copy','data'] if p.stem.startswith('pad_') else names);w.writerows(out)
 print('trigger', [r[0] for r in out if r[1]])
 with p.with_suffix('.events.txt').open('w') as dst:
  print('first last  rst own hs ls term xcvr op dp stp nxt dir '+('copy' if p.stem.startswith('pad_') else "result")+' data',file=dst)
  for bits,grp in itertools.groupby(out,key=lambda r:r[3:]):
   g=list(grp)
   print('%5d %5d'%(g[0][0],g[-1][0]),*bits[:-2],'%02X %02X'%tuple(bits[-2:]),file=dst)
