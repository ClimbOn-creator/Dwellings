import test from 'node:test';import assert from 'node:assert/strict';
import {onRequestGet as status,onRequestPost as signup} from '../functions/api/webinar-signup.js';
import {onRequestGet as confirmGet,onRequestPost as confirm} from '../functions/api/webinar/confirm.js';
import {onRequestGet as unsubscribeGet,onRequestPost as unsubscribe} from '../functions/api/webinar/unsubscribe.js';
const env={WEBINAR_SIGNUP_ENABLED:'true',SUPABASE_URL:'https://db.test',SUPABASE_SERVICE_ROLE_KEY:'server',RESEND_API_KEY:'email-secret',WEBINAR_FROM_EMAIL:'Pactus <events@pact.test>',WEBINAR_TOKEN_SECRET:'x'.repeat(40),WEBINAR_PUBLIC_ORIGIN:'https://pact.test'};
const body={name:'Alex',email:'alex@example.test',phone:'',consent:true};
const request=(data=body,origin='https://pact.test')=>new Request('https://pact.test/api/webinar-signup',{method:'POST',headers:{'content-type':'application/json',origin,'cf-connecting-ip':'192.0.2.1'},body:JSON.stringify(data)});
const action=token=>new Request('https://pact.test/api/webinar/confirm',{method:'POST',headers:{origin:'https://pact.test'},body:new URLSearchParams({token})});
const j=(b,s=200)=>Response.json(b,{status:s});
async function mocked(fetcher,run){const old=globalThis.fetch;globalThis.fetch=fetcher;try{await run();}finally{globalThis.fetch=old;}}
test('availability is false without email setup; signup cannot claim success',async()=>{
 assert.deepEqual(await status({env:{}}).json(),{available:false});
 await mocked(()=>{throw Error('no network expected');},async()=>assert.equal((await signup({request:request(),env:{}})).status,503));
});
test('cross-origin and missing consent are rejected before storage',async()=>{
 await mocked(()=>{throw Error('no network expected');},async()=>{
  assert.equal((await signup({request:request(body,'https://other.test'),env})).status,403);
  assert.equal((await signup({request:request({...body,consent:false}),env})).status,400);
  assert.equal((await signup({request:request(null),env})).status,400);
  assert.equal((await signup({request:request({...body,name:'x'.repeat(5000)}),env})).status,400);
 });
});
test('rate limit and confirmed duplicate never send another email',async()=>{
 for(const result of [{send:false,limited:true},{send:false}]){
  let emails=0;await mocked(async(url)=>{if(String(url).includes('resend')){emails++;return j({});}return j(result);},async()=>assert.equal((await signup({request:request(),env})).status,result.limited?429:202));assert.equal(emails,0);
 }
});
test('pending private record precedes email; public response reveals no contact or token',async()=>{
 const order=[];let payload;await mocked(async(url,opts)=>{
  if(String(url).includes('pact_request')){order.push('store');payload=JSON.parse(opts.body);assert.equal(payload.p_email,body.email);assert.notEqual(payload.p_ip_key,'192.0.2.1');return j({send:true,id:'id',unsubscribe_token:'a'.repeat(64)});}
  order.push('email');const email=JSON.parse(opts.body);assert(email.text.includes('/api/webinar/confirm?token='));assert(email.text.includes('/api/webinar/unsubscribe?token='));assert(!email.text.includes(payload.p_token_hash));return j({id:'mail'});
 },async()=>{const r=await signup({request:request(),env});assert.equal(r.status,202);assert.deepEqual(await r.json(),{status:'check_email'});});assert.deepEqual(order,['store','email']);
});
test('email failure is not reported as a successful signup',async()=>{
 const calls=[];await mocked(async(url)=>{calls.push(String(url));if(String(url).includes('pact_request'))return j({send:true,id:'id',unsubscribe_token:'a'.repeat(64)});if(String(url).includes('resend'))return j({},500);return j(null);},async()=>assert.equal((await signup({request:request(),env})).status,503));assert(calls.some(s=>s.includes('delivery_failed')));
});
test('opening email links never mutates signup state',async()=>{
 await mocked(()=>{throw Error('GET cannot mutate');},async()=>{for(const get of [confirmGet,unsubscribeGet]){const r=get({request:new Request('https://pact.test/api/webinar/confirm?token='+'a'.repeat(64))});assert.equal(r.status,200);assert((await r.text()).includes('method="post"'));}});
});
test('duplicate confirmation does not notify the owner again',async()=>{
 let emails=0;await mocked(async(url)=>{if(String(url).includes('resend'))emails++;return j({ok:true,new:false});},async()=>{const r=await confirm({request:action('a'.repeat(64)),env:{...env,WEBINAR_ADMIN_EMAIL:'owner@pact.test'}});assert.equal(r.status,200);});assert.equal(emails,0);
});
test('unsubscribe remains usable when new signups are switched off',async()=>{
 let changed=false;await mocked(async()=>{changed=true;return j(null);},async()=>assert.equal((await unsubscribe({request:action('a'.repeat(64)),env:{...env,WEBINAR_SIGNUP_ENABLED:'false',RESEND_API_KEY:''}})).status,200));assert(changed);
});

test('Pactus sends use the configured sender and optional reply inbox',async()=>{
 const {send}=await import('../functions/_lib/webinar.js');
 await mocked(async(url,opts)=>{const mail=JSON.parse(opts.body);assert.equal(mail.from,'Pactus <webinars@pactus.ca>');assert.equal(mail.reply_to,'team@example.test');assert.equal(mail.subject,'Pactus webinar');return j({id:'fixture'});},async()=>{await send({...env,WEBINAR_FROM_EMAIL:'Pactus <webinars@pactus.ca>',WEBINAR_REPLY_TO:'team@example.test'},{to:['attendee@example.test'],subject:'Pactus webinar',text:'Fixture message'},'fixture');});
});
