// The four share functions, with fakes, then on a test Postgres.
// Run from this folder: npm install --no-save @electric-sql/pglite && node shares.test.mjs
import {PGlite} from '@electric-sql/pglite'; import fs from 'fs';
import {createShare} from '../functions/create-share/handler.ts';
import {claimShare} from '../functions/claim-share/handler.ts';
import {confirmShare} from '../functions/confirm-share/handler.ts';
import {cancelShare} from '../functions/cancel-share/handler.ts';
const db=new PGlite(); let n=0,bad=0;
const q=async(s,p)=>(await db.query(s,p)).rows;
const ok=(l,c)=>{n++;if(!c)bad++;console.log(c?'ok  ':'FAIL',l)};
const hash=c=>c.repeat(64), secret='s'.repeat(40);
const request=(body,{method='POST',headers={}}={})=>new Request('https://x.example/f',{method,duplex:'half',headers:{'content-type':'application/json','x-forwarded-for':'203.0.113.9, 10.0.0.1',...headers},body:method==='GET'?undefined:body instanceof ReadableStream||typeof body==='string'?body:JSON.stringify(body)});
const read=async res=>({status:res.status,body:await res.json(),type:res.headers.get('content-type'),cache:res.headers.get('cache-control')});

// With fakes
const good={lookup_hash:hash('a'),manage_hash:hash('b'),kind:'share',package:'TWFyeQ=='};
const make=async(fields={},{over=()=>false,save,key=secret,...o}={})=>{
 const out={rows:[],keys:[],logs:[]};
 const res=await createShare(o.body===undefined?request({...good,...fields},o):request(o.body,o),{secret:key,log:w=>out.logs.push(w),overLimit:async(k,m)=>{out.keys.push([k,m]);return over(out.keys.length)},save:save??(async r=>{out.rows.push(r);return{id:'1',expires_at:'2027'}})});
 return{...out,...await read(res)};
};
let r=await make();
ok('a package is stored',r.status===201&&r.rows.length===1&&r.body.id==='1'&&r.cache==='no-store');
ok('only the four fields are stored',Object.keys(r.rows[0]).sort().join()==='ciphertext,kind,lookup_hash,manage_hash');
ok('an extra field is ignored',Object.keys((await make({status:'collected',name:'x'})).rows[0]).length===4);
ok('the address is only passed on scrambled',r.keys.every(([k])=>/^[0-9a-f]{64}$/.test(k))&&!JSON.stringify(r).includes('203.0.113.9'));
ok('the largest package fits',(await make({package:'A'.repeat(1_400_000)})).status===201);
const refused=[
 ['a package that is too large',413,{package:'A'.repeat(1_400_001)}],['a body that is too large',413,{package:'A'.repeat(1_500_000)}],
 ['no package',400,{package:''}],['a package that is not base64',400,{package:'Mary <b>'}],['an unknown kind',400,{kind:'gift'}],
 ['a hash that is not one',400,{lookup_hash:'A'.repeat(64)}],['a token instead of a hash',400,{manage_hash:'token'}],['a hash of the wrong type',400,{lookup_hash:[hash('a')]}],
 ['GET',400,{},{method:'GET'}],['another content type',400,{},{headers:{'content-type':'text/plain'}}],['no JSON',400,{},{body:'Mary'}],['a list',400,{},{body:'[]'}],['null',400,{},{body:'null'}],
 ['a caller over the limit',429,{},{over:i=>i===1}],['everyone over the limit',429,{},{over:i=>i===2}],['a missing secret',500,{},{key:''}],
 ['a database fault',500,{},{save:async()=>{throw new Error('TWFyeQ== 203.0.113.9')}}]];
for(const[l,status,f,o]of refused){r=await make(f,o);ok(l+' is refused',r.status===status&&!r.rows.length&&Object.keys(r.body).join()==='error');ok(l+' logs nothing private',!/TWFy|203|aaaa/.test(r.logs.join()))}
let pulled=0;const endless=new ReadableStream({pull(c){pulled++;c.enqueue(new Uint8Array(65536).fill(120))}});
ok('an endless body is cut off',(await make({},{body:endless})).status===413&&pulled<30);

// On a test Postgres
await db.exec(`create role anon;create role authenticated;create role service_role bypassrls;`);
for(const f of fs.readdirSync('../migrations').sort().filter(f=>!/clean_up|send_reminders|server_keys/.test(f))) await db.exec(fs.readFileSync('../migrations/'+f,'utf8'));
await db.exec('set role service_role');
let free=true;
const deps={secret,log(){},overLimit:async(k,m)=>!free&&(await q('select hit_rate_limit($1,$2) v',[k,m]))[0].v,
 save:async x=>(await q('insert into shares(lookup_hash,manage_hash,kind,ciphertext) values($1,$2,$3,$4) returning id,expires_at',[x.lookup_hash,x.manage_hash,x.kind,x.ciphertext]))[0],
 claim:async(l,c)=>{const[x]=await q('select * from claim_share($1,$2)',[l,c]);return x?{kind:x.share_kind,package:x.package}:null},
 confirm:async(l,c)=>(await q('select confirm_share($1,$2) v',[l,c]))[0].v,cancel:async(i,m)=>(await q('select cancel_share($1,$2) v',[i,m]))[0].v};
const go=async(f,body)=>read(await f(request(body),deps));
const create=l=>go(createShare,{...good,lookup_hash:hash(l)}), claim=(l,c)=>go(claimShare,{lookup_hash:hash(l),claim_hash:hash(c)}), confirm=(l,c)=>go(confirmShare,{lookup_hash:hash(l),claim_hash:hash(c)});
const one=await create('1'); ok('created, for seven days',one.status===201&&Math.round((new Date(one.body.expires_at)-Date.now())/864e5)===7);
r=await claim('1','c'); ok('claimed, with the same package',r.status===200&&r.body.package===good.package&&r.body.kind==='share');
ok('the same phone may try again',(await claim('1','c')).status===200);
const no=JSON.stringify(await claim('1','d')); ok('another phone may not',no.includes('404'));
ok('another phone cannot confirm',(await confirm('1','d')).status===404);
ok('confirmed',(await confirm('1','c')).status===200);
ok('the package is erased',(await q(`select ciphertext c,status s from shares where lookup_hash=$1`,[hash('1')]))[0].c===null);
const two=await create('2');
ok('a wrong token does not cancel',(await go(cancelShare,{id:two.body.id,manage_hash:hash('0')})).status===404);
ok('cancelled',(await go(cancelShare,{id:two.body.id,manage_hash:hash('b')})).status===200);
await create('3'); await q(`update shares set created_at=now()-interval '8 days',expires_at=now()-interval '1 day' where lookup_hash=$1`,[hash('3')]);
const answers=[no]; for(const l of['1','2','3','4'])answers.push(JSON.stringify(await claim(l,'d')));
ok('used, cancelled, expired, reserved and unknown get one and the same answer',new Set(answers).size===1);
ok('a duplicate link is not stored',(await create('1')).status===500);
ok('an id that is not one is refused',(await go(cancelShare,{id:"1' or '1'='1",manage_hash:hash('b')})).status===400);
for(const f of[claimShare,confirmShare,cancelShare])ok(f.name+' refuses a long body',(await read(await f(request('x'.repeat(2000)),deps))).status===413);
free=false; let last; for(let i=0;i<61;i++)last=await claim('4','d'); ok('the 61st claim in an hour is turned away',last.status===429);
console.log(n,'checks,',bad,'failed',(await q('select version() v'))[0].v.slice(0,16));
if(bad)process.exit(1);
