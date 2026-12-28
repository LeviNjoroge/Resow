// The waitlist table on a test Postgres, then the function's logic with fakes, then both together.
// Run from this folder: npm install --no-save @electric-sql/pglite && node waitlist.test.mjs
import {PGlite} from '@electric-sql/pglite'; import fs from 'fs';
import {joinWaitlist} from '../functions/join-waitlist/handler.ts';
import {submitFeedback} from '../functions/submit-feedback/handler.ts';
const db=new PGlite(); let n=0,bad=0;
const q=async(s,p)=>(await db.query(s,p)).rows;
const ok=(l,c)=>{n++;if(!c)bad++;console.log(c?'ok  ':'FAIL',l)};
const fails=async(l,s,p)=>{let e=false;try{await db.query(s,p)}catch{e=true}ok(l,e)};
await db.exec(`create role anon;create role authenticated;create role service_role bypassrls;`);
// Supabase gives these roles every new table by default. The migration has to take it back.
await db.exec(`alter default privileges in schema public grant all on tables to anon,authenticated,service_role;`);
for(const f of fs.readdirSync('../migrations').sort().filter(f=>!/clean_up|send_reminders|server_keys/.test(f))) await db.exec(fs.readFileSync('../migrations/'+f,'utf8'));

// The table
await db.exec('set role service_role');
const put=`insert into waitlist(email) values($1)`;
const [first]=await q(put+' returning *',['someone@example.com']);
ok('saved with a time',first.joined_at instanceof Date);
ok('holds an id, an email and a time only',Object.keys(first).join()==='id,email,joined_at');
await fails('the same address twice refused',put,['someone@example.com']);
await fails('capital letters refused',put,['Someone@example.com']);
await fails('spaces around it refused',put,[' other@example.com ']);
await fails('missing email refused',put,[null]);
await fails('empty email refused',put,['']);
await fails('broken email refused',put,['someone@']);
await fails('long email refused',put,['a'.repeat(250)+'@example.com']);
await q('delete from waitlist');
await q(`insert into waitlist(email,joined_at) values('old@example.com',now()-interval '12 months 1 day'),('almost@example.com',now()-interval '11 months')`);
await q(`insert into feedback(kind,message,status) values('idea','done','handled'),('idea','open','new')`);
await q(`insert into shares(lookup_hash,manage_hash,kind,ciphertext,created_at,expires_at) values($1,$1,'share','x',now()-interval '8 days',now()-interval '1 day')`,['a'.repeat(64)]);
await q(`insert into push_devices(manage_hash,endpoint,p256dh,auth_secret,last_seen_at) values($1,'https://push.example/1','k','a',now()-interval '181 days')`,['a'.repeat(64)]);
await q(`insert into rate_limits(key_hash,window_start) values('x',now()-interval '2 days')`);
await q('select purge_expired()');
ok('purge removes 12 month old addresses',(await q('select email from waitlist')).map(r=>r.email).join()==='almost@example.com');
ok('purge still removes handled feedback only',(await q('select message from feedback')).map(r=>r.message).join()==='open');
for(const t of['shares','push_devices','rate_limits'])ok('purge still clears '+t,(await q('select 1 from '+t)).length===0);
await db.exec('reset role');
for(const role of['anon','authenticated']){await db.exec('set role '+role);
 await fails(role+' cannot read the list','select * from waitlist');
 await fails(role+' cannot join directly',put,['x@example.com']);
 await fails(role+' cannot change the list',`update waitlist set joined_at=now()`);
 await fails(role+' cannot delete from the list','delete from waitlist');
 await fails(role+' cannot run the purge','select purge_expired()');await db.exec('reset role');}
ok('row level security is on',(await q(`select relrowsecurity v from pg_class where relname='waitlist'`))[0].v);
ok('there are no policies',(await q(`select 1 from pg_policies where tablename='waitlist'`)).length===0);

// The function, with fakes
const site='https://resow.lensor.tech';
const form={'content-type':'application/x-www-form-urlencoded','x-forwarded-for':'203.0.113.9, 10.0.0.1',origin:site};
const send=async(fields={},{headers={},method='POST',body,over=()=>false,save,secret='s'.repeat(40)}={})=>{
 const out={rows:[],keys:[],logs:[]};
 const req=new Request('https://x.example/join-waitlist',{method,headers:{...form,...headers},body:method==='GET'?undefined:body??new URLSearchParams({email:'someone@example.com',website:'',...fields}).toString()});
 for(const[k,v]of Object.entries(headers))if(v===null)req.headers.delete(k);
 const res=await joinWaitlist(req,{site,secret,log:w=>out.logs.push(w),overLimit:async(k,m)=>{out.keys.push([k,m]);return over(out.keys.length)},save:save??(async r=>{out.rows.push(r)})});
 return{...out,status:res.status,to:res.headers.get('location').replace(site+'/waitlist/',''),cache:res.headers.get('cache-control'),empty:(await res.text())===''};
};
let r=await send({email:'  Someone@Example.COM '});
ok('good form is saved trimmed and in small letters, then joined',r.to==='joined'&&r.status===303&&r.cache==='no-store'&&r.empty&&r.rows.join()==='someone@example.com');
ok('nothing is logged',r.logs.length===0);
ok('the address is only passed on scrambled',r.keys.length===2&&r.keys.every(([k])=>/^[0-9a-f]{64}$/.test(k))&&!JSON.stringify(r.keys).includes('203.0.113.9'));
ok('another secret gives another code',(await send({},{secret:'t'.repeat(40)})).keys[0][0]!==r.keys[0][0]);
ok('another caller gives another code',(await send({},{headers:{'x-forwarded-for':'203.0.113.10'}})).keys[0][0]!==r.keys[0][0]);
const theirs=[];await submitFeedback(new Request('https://x.example',{method:'POST',headers:form,body:'kind=idea&message=x'}),{site,secret:'s'.repeat(40),log(){},overLimit:async k=>{theirs.push(k);return false},save:async()=>{}});
ok('never shares a count with feedback',theirs.length===2&&!r.keys.some(([k])=>theirs.includes(k)));
for(const[l,email]of[['empty email',''],['blank email','  '],['incomplete email','someone@home'],['no @','someone.example.com'],['two addresses','a@example.com,b@example.com'],['a comma','a,b@example.com'],['a new line','a@example.com\r\nb'],['NUL','a\0b@example.com'],['long email','a'.repeat(250)+'@example.com']]){r=await send({email});ok(l+' goes to the check page, unsaved',r.to==='check'&&!r.rows.length&&!r.logs.length)}
ok('a missing field goes to the check page',(await send({},{body:'x=1'})).to==='check');
const refused=[['filled trap',{website:'http://spam.example'},{}],['other origin',{},{headers:{origin:'https://evil.example'}}],['no origin',{},{headers:{origin:null}}],['hidden origin',{},{headers:{origin:'null'}}],['wrong type',{},{headers:{'content-type':'application/json'}}],['too large body',{},{body:'email='+'x'.repeat(5000)}],['GET',{},{method:'GET'}],['caller over the limit',{},{over:i=>i===1}],['everyone over the limit',{},{over:i=>i===2}],['missing secret',{},{secret:''}],['database fault',{},{save:async()=>{throw new Error('someone@example.com')}}]];
const answers=new Set();
for(const[l,f,o]of refused){r=await send(f,o);answers.add(r.status+r.to+r.empty);ok(l+' is not saved',r.to==='not-sent'&&!r.rows.length);ok(l+' logs nothing private',!/someone|example|203/.test(r.logs.join()))}
ok('every refusal looks the same',answers.size===1);
let pulled=0;const endless=new ReadableStream({pull(c){pulled++;c.enqueue(new Uint8Array(1024).fill(120))}});
const big=await joinWaitlist(new Request('https://x.example',{method:'POST',duplex:'half',body:endless,headers:form}),{site,secret:'s'.repeat(40),log(){},overLimit:async()=>false,save:async()=>{}});
ok('an endless body is cut off',big.headers.get('location').endsWith('not-sent')&&pulled<12);

// Both together, saving with the statement that the upsert in index.ts becomes
await db.exec('set role service_role'); await q('delete from waitlist');
const live=async email=>{const res=await joinWaitlist(new Request('https://x.example',{method:'POST',headers:form,body:new URLSearchParams({email,website:''})}),{site,secret:'s'.repeat(40),log(){},save:async e=>{await q(put+' on conflict (email) do nothing',[e])},overLimit:async(k,m)=>(await q('select hit_rate_limit($1,$2) v',[k,m]))[0].v});
 return JSON.stringify([res.status,[...res.headers],await res.text()])};
const fresh=await live('one@example.com');
await q(`update waitlist set joined_at=now()-interval '3 months'`);const before=(await q('select id,joined_at::text t from waitlist'))[0];
const again=await live(' ONE@example.com');const after=await q('select id,joined_at::text t from waitlist');
ok('joined',fresh.includes('/waitlist/joined'));
ok('someone already on the list gets exactly the same answer',again===fresh);
ok('and stays there once, with the first date',after.length===1&&after[0].id===before.id&&after[0].t===before.t);
const pages=[];for(let i=2;i<11;i++)pages.push(/waitlist\/([a-z-]+)/.exec(await live(`p${i}@example.com`))[1]);
ok('ten an hour are saved, the eleventh is not',pages.join()===[...Array(8).fill('joined'),'not-sent'].join()&&(await q('select count(*)::int v from waitlist'))[0].v===9);
console.log(n,'checks,',bad,'failed',(await q('select version() v'))[0].v.slice(0,16));
if(bad)process.exit(1);
