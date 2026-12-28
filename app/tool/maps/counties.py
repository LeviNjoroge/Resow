import pyarrow.dataset as ds, pyarrow.fs as fs, pyarrow.compute as pc, time,sys,os
import shapely, json
out=sys.argv[1]; t=time.time()
s3=fs.S3FileSystem(anonymous=True,region='us-west-2',proxy_options=os.environ.get('HTTPS_PROXY'),tls_ca_file_path='/root/.ccr/ca-bundle.crt')
d=ds.dataset('overturemaps-us-west-2/release/2026-12-16.0/theme=divisions/type=division_area/',filesystem=s3,format='parquet')
print(d.schema.names)
b=pc.field
f=(b('country')=='KE')&(b('subtype')=='region')&(b('bbox','xmin')>33)&(b('bbox','xmax')<43)&(b('bbox','ymin')>-6)&(b('bbox','ymax')<6)
tb=d.to_table(columns=['id','names','region','class','sources','geometry'],filter=f)
print(tb.num_rows,time.time()-t)
feats=[]
for r in tb.to_pylist():
    g=shapely.from_wkb(r['geometry']); print(r['region'],r['names']['primary'],r['class'],r['sources'][0].get('dataset'),r['sources'][0].get('license'),[round(x,2) for x in g.bounds])
    feats.append({'type':'Feature','properties':{'name':r['names']['primary'],'code':r['region'],'class':r['class']},'geometry':shapely.geometry.mapping(g)})
json.dump({'type':'FeatureCollection','features':feats},open(out,'w'))
