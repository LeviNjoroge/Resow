import json,sys,re
from shapely.geometry import shape,mapping
d=json.load(open(sys.argv[1])); out=sys.argv[2]; m={}
for f in d['features']:
    p=f['properties']
    if not p['code']: continue
    m.setdefault(p['code'],{})[p['class']]=(p['name'],shape(f['geometry']))
for c,v in sorted(m.items()):
    name,g=v['land']; name=name.replace('`',"’")
    slug=re.sub('[^a-z]+','-',name.lower().replace('’','')).strip('-')
    g=g.buffer(0.01).simplify(0.002)   # about 1 km over the border, so the edge is not a cliff
    json.dump({'type':'Feature','properties':{'name':name},'geometry':mapping(g)},open(f'{out}/{slug}.json','w'))
print(len(m))
