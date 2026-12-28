import {databaseReady,hash,formToken,rpc,send,sameOrigin,confirmationPage} from '../../_lib/webinar.js';
const valid = token => typeof token==='string'&&/^[a-f0-9]{64}$/.test(token);
export function onRequestGet({request}) {
 const token=new URL(request.url).searchParams.get('token');
 if(!valid(token))return confirmationPage({title:'That link is incomplete.',text:'Please request a new confirmation from the webinar page.'},400);
 // GET is read-only so email scanners cannot opt anyone in.
 return confirmationPage({title:'Stay in the conversation.',text:'Confirm that you would like updates about Pactus’s free webinars, held six times a year.',token,action:'/api/webinar/confirm',button:'Confirm my webinar updates'});
}
export async function onRequestPost({request,env}) {
 if(!databaseReady(env)||!sameOrigin(request,env))return confirmationPage({title:'Please try again shortly.',text:'Confirmation is temporarily unavailable.'},503);
 const token=await formToken(request).catch(()=>null);
 if(!valid(token))return confirmationPage({title:'That link is incomplete.',text:'Please request a new confirmation from the webinar page.'},400);
 try{
  const lead=await rpc(env,'pact_confirm_webinar_updates',{p_hash:await hash(token)});
  if(!lead.ok)return confirmationPage({title:'Please request a fresh link.',text:'This confirmation has expired or is no longer active.'},400);
  if(lead.new&&env.WEBINAR_ADMIN_EMAIL){
   // The private database is the durable lead record if notification fails.
   try{await send(env,{to:[env.WEBINAR_ADMIN_EMAIL],subject:'Confirmed Pactus webinar interest',text:`Name: ${lead.name}\nEmail: ${lead.email}\nPhone: ${lead.phone||'Not provided'}\n\nConfirmed webinar updates only; no consultation booked.`},`webinar-lead-${lead.id}`);}catch{}
  }
  return confirmationPage({title:'You’re on the list.',text:'We’ll email you when the next webinar is announced. This does not reserve a dated event or book a consultation.'});
 }catch{return confirmationPage({title:'Please try again shortly.',text:'Your confirmation could not be completed yet.'},503);}
}
