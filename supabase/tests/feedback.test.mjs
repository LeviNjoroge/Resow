// The feedback table on a test Postgres, then the function's logic with fakes, then both together.
// Run from this folder: npm install --no-save @electric-sql/pglite && node feedback.test.mjs
import {PGlite} from '@electric-sql/pglite'; import fs from 'fs';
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
const add=(k,m,e=null)=>q(`insert into feedback(kind,message,reply_email) values($1,$2,$3) returning *`,[k,m,e]);
const [first]=await add('idea','Please add a dark theme','someone@example.com');
ok('saved as new, with a time',first.status==='new'&&first.created_at instanceof Date);
ok('the email is optional',(await add('other','Thank you'))[0].reply_email===null);
ok('2000 characters fit',(await add('problem','é'.repeat(2000))).length===1);
const put=`insert into feedback(kind,message,reply_email) values($1,$2,$3)`;
await fails('2001 characters refused',put,['idea','x'.repeat(2001),null]);
await fails('empty message refused',put,['idea','',null]);
await fails('blank message refused',put,['idea',' \n ',null]);
await fails('missing message refused',put,['idea',null,null]);
await fails('unknown kind refused',put,['praise','x',null]);
await fails('broken email refused',put,['idea','x','someone@']);
await fails('long email refused',put,['idea','x','a'.repeat(250)+'@example.com']);
await fails('unknown status refused',`update feedback set status='read' where id=$1`,[first.id]);
await q(`delete from feedback`);
await q(`insert into feedback(kind,message,status,created_at) values('idea','old','new',now()-interval '12 months 1 day'),('idea','almost','new',now()-interval '11 months'),('idea','done','handled',now())`);
await q(`insert into shares(lookup_hash,manage_hash,kind,ciphertext,created_at,expires_at) values($1,$1,'share','x',now()-interval '8 days',now()-interval '1 day')`,['a'.repeat(64)]);
await q(`select purge_expired()`);
ok('purge removes handled and 12 month old feedback',(await q(`select message from feedback`)).map(r=>r.message).join()==='almost');
ok('purge still removes expired shares',(await q(`select 1 from shares`)).length===0);
await db.exec('reset role');
for(const role of['anon','authenticated']){await db.exec('set role '+role);
 await fails(role+' cannot read feedback','select * from feedback');
 await fails(role+' cannot write feedback',put,['idea','x',null]);
 await fails(role+' cannot delete feedback','delete from feedback');
 await fails(role+' cannot run the purge','select purge_expired()');await db.exec('reset role');}
ok('row level security is on',(await q(`select relrowsecurity v from pg_class where relname='feedback'`))[0].v);

// The function, with fakes
const site='https://resow.lensor.tech';
const good={kind:'idea',message:'Please add a dark theme',email:'',website:''};
const send=async(fields={},{headers={},method='POST',body,over=()=>false,save,secret='s'.repeat(40)}={})=>{
 const out={rows:[],keys:[],logs:[]};
 const req=new Request('https://x.example/submit-feedback',{method,headers:{origin:site,'content-type':'application/x-www-form-urlencoded','x-forwarded-for':'203.0.113.9, 10.0.0.1',...headers},body:method==='GET'?undefined:body??new URLSearchParams({...good,...fields}).toString()});
 for(const[k,v]of Object.entries(headers))if(v===null)req.headers.delete(k);
 const res=await submitFeedback(req,{site,secret,log:w=>out.logs.push(w),overLimit:async(k,m)=>{out.keys.push([k,m]);return over(out.keys.length)},save:save??(async r=>{out.rows.push(r)})});
 return{...out,status:res.status,to:res.headers.get('location').replace(site+'/feedback/',''),empty:(await res.text())===''};
};
let r=await send({email:' someone@example.com '});
ok('good form is saved, then thanks',r.to==='thanks'&&r.status===303&&r.rows.length===1&&r.rows[0].reply_email==='someone@example.com');
ok('only kind, message and email are saved',Object.keys(r.rows[0]).join()==='kind,message,reply_email');
ok('the address is only passed on scrambled',r.keys.every(([k])=>/^[0-9a-f]{64}$/.test(k))&&!JSON.stringify(r).includes('203.0.113.9'));
ok('another secret gives another code',(await send({},{secret:'t'.repeat(40)})).keys[0][0]!==r.keys[0][0]);
ok('another caller gives another code',(await send({},{headers:{'x-forwarded-for':'203.0.113.10'}})).keys[0][0]!==r.keys[0][0]);
ok('no email is saved as none',(await send()).rows[0].reply_email===null);
ok('2001 characters with new lines do not',(await send({message:'a\r\n'.repeat(999)+'abc'})).to==='check');
r=await send({message:('a\r\n'.repeat(999)+'ab')}); ok('2000 characters with new lines fit',r.to==='thanks'&&r.rows[0].message.length===2000);
ok('2000 of the widest characters fit the size limit',(await send({message:'水'.repeat(2000)})).to==='thanks');
ok('NUL and other control characters are dropped',(await send({message:'a\0b\x07c'})).rows[0].message==='abc');
for(const[l,f]of[['empty message',{message:'  \r\n '}],['long message',{message:'x'.repeat(2001)}],['unknown kind',{kind:'praise'}],['incomplete email',{email:'someone@home'}],['long email',{email:'a'.repeat(250)+'@example.com'}]]){r=await send(f);ok(l+' goes to the check page, unsaved',r.to==='check'&&!r.rows.length)}
const refused=[['filled trap',{website:'http://spam.example'},{}],['other origin',{},{headers:{origin:'https://evil.example'}}],['no origin',{},{headers:{origin:null}}],['hidden origin',{},{headers:{origin:'null'}}],['wrong type',{},{headers:{'content-type':'application/json'}}],['too large body',{},{body:'message='+'x'.repeat(30000)}],['GET',{},{method:'GET'}],['caller over the limit',{},{over:i=>i===1}],['everyone over the limit',{},{over:i=>i===2}],['missing secret',{},{secret:''}],['database fault',{},{save:async()=>{throw new Error('Please add a dark theme someone@example.com')}}]];
const answers=new Set();
for(const[l,f,o]of refused){r=await send(f,o);answers.add(r.status+r.to+r.empty);ok(l+' is not saved',r.to==='not-sent'&&!r.rows.length);ok(l+' logs nothing private',!/dark theme|example|203/.test(r.logs.join()))}
ok('every refusal looks the same',answers.size===1);
let pulled=0;const endless=new ReadableStream({pull(c){pulled++;c.enqueue(new Uint8Array(1024).fill(120))}});
const big=await submitFeedback(new Request('https://x.example',{method:'POST',duplex:'half',body:endless,headers:{origin:site,'content-type':'application/x-www-form-urlencoded'}}),{site,secret:'s'.repeat(40),log(){},overLimit:async()=>false,save:async()=>{}});
ok('an endless body is cut off',big.headers.get('location').endsWith('not-sent')&&pulled<40);

// Both together
await db.exec('set role service_role'); await q('delete from feedback');
const real={save:async x=>{await q(put,[x.kind,x.message,x.reply_email])},over:null};
const live=()=>submitFeedback(new Request('https://x.example',{method:'POST',headers:{origin:site,'content-type':'application/x-www-form-urlencoded','x-forwarded-for':'203.0.113.9'},body:new URLSearchParams(good)}),{site,secret:'s'.repeat(40),log(){},save:real.save,overLimit:async(k,m)=>(await q('select hit_rate_limit($1,$2) v',[k,m]))[0].v});
const pages=[];for(let i=0;i<6;i++)pages.push((await live()).headers.get('location').split('/').pop());
ok('five an hour are saved, the sixth is not',pages.join()==='thanks,thanks,thanks,thanks,thanks,not-sent'&&(await q('select count(*)::int v from feedback'))[0].v===5);
console.log(n,'checks,',bad,'failed',(await q('select version() v'))[0].v.slice(0,16));
if(bad)process.exit(1);
