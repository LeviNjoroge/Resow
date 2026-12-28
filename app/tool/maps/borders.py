import json,sys,re,shapely,subprocess
from shapely.geometry import shape
d=json.load(open(sys.argv[1])); sizes={}
for l in open(sys.argv[2]):
    p=l.split()
    if p[1]=='15': sizes[p[0]]=float(p[-2])/(1000 if p[-1]=='kB' else 1)
rows=[]
for f in d['features']:
    p=f['properties']
    if p['code'] and p['class']=='land': rows.append((p['name'].replace('`','’'),shapely.set_precision(shape(f['geometry']),0.0001)))
rows.sort(key=lambda r:r[0])
geoms=shapely.coverage_simplify([g for _,g in rows],0.004)
out=[]
for (n,_),g in zip(rows,geoms):
    polys=g.geoms if g.geom_type=='MultiPolygon' else [g]
    rings=[]
    for q in polys:
        for r in [q.exterior,*q.interiors]:
            rings.append([v for x,y in list(r.coords)[:-1] for v in (round(y*1000),round(x*1000))])
    i=re.sub('[^a-z]+','-',n.lower().replace('’','')).strip('-')
    out.append({'id':i,'name':n,'mb':round(sizes[i]) or 1,'edge':rings})
s='[\n'+',\n'.join(json.dumps(o,ensure_ascii=False,separators=(',',':')) for o in out)+'\n]\n'
open(sys.argv[3],'w').write(s); print(len(out),len(s))
