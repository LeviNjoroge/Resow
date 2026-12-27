// Web reminders: the three functions' logic against the real tables on a test Postgres.
// Run from this folder: npm install --no-save @electric-sql/pglite && node push.test.mjs
import {PGlite} from '@electric-sql/pglite'; import fs from 'fs';
import {registerPush} from '../functions/register-push/handler.ts';
import {syncReminders} from '../functions/sync-reminders/handler.ts';
import {sendReminders} from '../functions/send-reminders/handler.ts';
import {isPushAddress} from '../functions/_shared/push_address.ts';
const db=new PGlite(); let n=0,bad=0;
const q=async(s,p)=>(await db.query(s,p)).rows;
const ok=(l,c)=>{n++;if(!c)bad++;console.log(c?'ok  ':'FAIL',l)};
await db.exec(`create role anon;create role authenticated;create role service_role bypassrls;`);
for(const f of fs.readdirSync('../migrations').sort().filter(f=>!/clean_up|send_reminders|server_keys/.test(f))) await db.exec(fs.readFileSync('../migrations/'+f,'utf8'));
await db.exec('set role service_role');

// The same questions the index.ts files ask Supabase, in SQL.
const logs=[],keys=[]; let now=new Date(),broken=null;
const may=async(name,run)=>{if(broken===name)throw new Error('secret words from the database');return run()};
const shared={secret:'s'.repeat(40),log:w=>logs.push(w),now:()=>now,
 overLimit:async(k,m)=>{keys.push(k);return(await q('select hit_rate_limit($1,$2) v',[k,m]))[0].v}};
const register={...shared,
 owner:async e=>(await q('select manage_hash from push_devices where endpoint=$1',[e]))[0]?.manage_hash??null,
 removeOthers:async(h,e)=>{await q('delete from push_devices where manage_hash=$1 and ($2::text is null or endpoint<>$2)',[h,e])},
 save:d=>may('save',()=>q(`insert into push_devices(manage_hash,endpoint,p256dh,auth_secret) values($1,$2,$3,$4)
  on conflict(endpoint) do update set manage_hash=$1,p256dh=$3,auth_secret=$4,last_seen_at=now()`,[d.manage_hash,d.endpoint,d.p256dh,d.auth_secret]))};
const sync={...shared,
 device:async h=>(await q('update push_devices set last_seen_at=now() where manage_hash=$1 returning id',[h]))[0]?.id??null,
 waiting:async d=>(await q('select client_ref from push_reminders where device_id=$1',[d])).map(r=>r.client_ref),
 remove:async(d,refs)=>{await q('delete from push_reminders where device_id=$1 and client_ref=any($2)',[d,refs])},
 save:async(d,times)=>{for(const t of times)await may('save',()=>q(`insert into push_reminders(device_id,client_ref,send_at) values($1,$2,$3)
  on conflict(device_id,client_ref) do update set send_at=$3,locked_until=null,attempts=0`,[d,t.client_ref,t.send_at]))}};
const call=async(what,deps,body,{method='POST',from='203.0.113.9'}={})=>{
 const res=await what(new Request('https://x.example/f',{method,headers:{'x-forwarded-for':from},body:method==='GET'?undefined:typeof body==='string'?body:JSON.stringify(body)}),deps);
 if((await res.text())!=='')throw new Error('an answer must have no words');
 return res.status};
const reg=(b,o)=>call(registerPush,register,b,o), syn=(b,o)=>call(syncReminders,sync,b,o);

// Addresses
const chrome='https://fcm.googleapis.com/fcm/send/abc:def';
ok('real push services are known',[chrome,'https://updates.push.services.mozilla.com/wpush/v2/x','https://wns2-par02p.notify.windows.com/w/?token=x','https://web.push.apple.com/x'].every(isPushAddress));
ok('no other address is',['http://fcm.googleapis.com/x','https://example.com/','https://fcm.googleapis.com.example.com/','https://fcm.googleapis.com:8443/x','https://a@fcm.googleapis.com/','https://169.254.169.254/','https://localhost/','https://x.push.apple.com.evil.example/','x',null,7,chrome+'a'.repeat(2048)].every(a=>!isPushAddress(a)));

// register-push
const token='a'.repeat(64),other='b'.repeat(64);
const good={token,endpoint:chrome,p256dh:'B'.repeat(87),auth:'c'.repeat(22)};
const devices=()=>q('select * from push_devices order by created_at');
ok('saved',await reg(good)===204&&(await devices()).length===1);
ok('the token itself is not kept',!JSON.stringify(await devices()).includes(token)&&/^[0-9a-f]{64}$/.test((await devices())[0].manage_hash));
await q(`update push_devices set last_seen_at=now()-interval '100 days'`);
ok('again refreshes the same one',await reg(good)===204&&(await devices()).length===1&&Date.now()-(await devices())[0].last_seen_at<60000);
ok('someone else cannot take an address over',await reg({...good,token:other})===409&&(await devices()).length===1);
ok('a new address replaces the old',await reg({...good,endpoint:chrome+'2'})===204&&(await devices()).map(d=>d.endpoint).join()===chrome+'2');
for(const[l,b]of Object.entries({'no body':'','not json':'{','a list':'[]','no token':{...good,token:undefined},'a short token':{...good,token:'abc'},'a capital token':{...good,token:'A'.repeat(64)},'a strange address':{...good,endpoint:'https://example.com/x'},'broken keys':{...good,p256dh:'x'},'a key with other letters':{...good,auth:'<'.repeat(22)},'too much':{...good,more:'x'.repeat(5000)}}))
 ok(l+' is refused',await reg(b)===400);
ok('only POST',await reg(null,{method:'GET'})===405);
ok('refusals changed nothing',(await devices()).length===1);

// sync-reminders
const ref=i=>`00000000-0000-4000-8000-${String(i).padStart(12,'0')}`;
const at=min=>new Date(now.getTime()+min*60000).toISOString();
const list=()=>q('select client_ref,send_at,attempts,locked_until from push_reminders order by send_at');
ok('times are saved',await syn({token,times:[{ref:ref(1),at:at(60)},{ref:ref(2),at:at(120)}]})===204&&(await list()).length===2);
ok('the list is replaced',await syn({token,times:[{ref:ref(2),at:at(180)},{ref:ref(3),at:at(240)}]})===204&&(await list()).map(r=>r.client_ref).join()===[ref(2),ref(3)].join());
ok('a changed time is moved',(await list())[0].send_at.toISOString()===at(180));
ok('an unknown browser is told to register',await syn({token:other,times:[]})===404);
ok('past times are left out',await syn({token,times:[{ref:ref(4),at:at(-1)},{ref:ref(3),at:at(240)}]})===204&&(await list()).length===1);
for(const[l,times]of Object.entries({'no list':undefined,'a ref with words':[{ref:'Mary',at:at(1)}],'a time with words':[{ref:ref(1),at:'tomorrow'}],'a time without zone':[{ref:ref(1),at:'2027-01-01T10:00:00'}],'an impossible time':[{ref:ref(1),at:'2027-13-41T10:00:00Z'}],'ten years ahead':[{ref:ref(1),at:at(5256000)}],'201 times':Array.from({length:201},(_,i)=>({ref:ref(i),at:at(9)})),'nothing in the list':[null]}))
 ok(l+' is refused',await syn({token,times})===400);
ok('refusals changed nothing',(await list()).length===1);
ok('200 times fit',await syn({token,times:Array.from({length:200},(_,i)=>({ref:ref(i),at:at(9+i)}))})===204&&(await list()).length===200);
ok('an empty list removes them all',await syn({token,times:[]})===204&&(await list()).length===0);
broken='save'; ok('a fault says only that',await syn({token,times:[{ref:ref(1),at:at(9)}]})===500&&await reg(good)===500);broken=null;

// send-reminders
const due=async(...refs)=>{await syn({token,times:refs.map(r=>({ref:r,at:at(5)}))});await q(`update push_reminders set send_at=now()-interval '1 minute'`)};
const sent=[]; let give=()=>201;
const deps={log:w=>logs.push(w),take:l=>q('select * from take_due_reminders($1)',[l]),
 send:async(d,m)=>{sent.push(m);return give(d)},
 removeReminder:id=>q('delete from push_reminders where id=$1',[id]),removeDevice:id=>q('delete from push_devices where id=$1',[id])};
const run=()=>sendReminders(new Request('https://x.example/',{method:'POST'}),deps).then(r=>r.status);
await due(ref(1),ref(2));
ok('due reminders are sent once and removed',await run()===204&&sent.length===2&&(await list()).length===0);
ok('a message holds only the ref',sent.map(m=>Object.keys(JSON.parse(m)).join()).join()==='ref,ref'&&sent.some(m=>m===JSON.stringify({ref:ref(1)})));
await due(ref(5)); give=()=>500; sent.length=0;
ok('one that failed is kept',await run()===204&&(await list()).length===1&&(await list())[0].attempts===1);
ok('and not tried again at once',await run()===204&&sent.length===1);
for(let i=0;i<4;i++){await q(`update push_reminders set locked_until=null`);await run()}
ok('three tries at most',sent.length===3);
give=()=>{throw new Error(chrome)}; await due(ref(6)); ok('no internet is a failure like any other',await run()===204&&(await list()).length===1);
give=()=>410; await due(ref(7)); ok('a browser that is gone is forgotten',await run()===204&&(await devices()).length===0&&(await list()).length===0);
await q(`insert into push_devices(manage_hash,endpoint,p256dh,auth_secret) values($1,'https://example.com/x','k','s')`,['c'.repeat(64)]);
await q(`insert into push_reminders(device_id,client_ref,send_at) select id,gen_random_uuid(),now()-interval '1 minute' from push_devices`);
sent.length=0; ok('a strange address is never called',await run()===204&&sent.length===0&&(await devices()).length===0);
give=()=>201; await reg(good);
await q(`insert into push_reminders(device_id,client_ref,send_at) select id,gen_random_uuid(),now()-interval '1 minute' from push_devices,generate_series(1,250)`);
ok('more than one batch in a minute',await run()===204&&sent.length===250&&(await list()).length===0);
ok('reading failing is a fault',await sendReminders(new Request('https://x.example/',{method:'POST'}),{...deps,take:async()=>{throw new Error('x')}}).then(r=>r.status)===500);

// Turning off, limits, and what is written down
await syn({token,times:[{ref:ref(1),at:at(9)}]});
ok('a wrong token removes nothing',await reg({token:other,remove:true})===204&&(await devices()).length===1);
ok('turning off removes the browser and its times',await reg({token,remove:true})===204&&(await devices()).length===0&&(await list()).length===0);
let last;for(let i=0;i<61;i++)last=await reg(good,{from:'203.0.113.77'});
ok('the 61st call in an hour is refused',last===429);
ok('another caller is not',await reg(good,{from:'203.0.113.78'})===204);
ok('callers are only kept scrambled',keys.every(k=>/^[0-9a-f]{64}$/.test(k))&&!JSON.stringify(await q('select * from rate_limits')).includes('203.0.113'));
ok('a missing secret is a fault, not an open door',await call(registerPush,{...register,secret:''},good)===500);
ok('logs hold no address, token or cause',logs.length>0&&logs.every(l=>/^(register-push|sync-reminders|send-reminders): (failed|\d+ not sent|could not read what is due)$/.test(l)));
console.log(n,'checks,',bad,'failed'); if(bad)process.exitCode=1;
