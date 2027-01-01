import {databaseReady,hash,formToken,rpc,send,sameOrigin,confirmationPage} from '../../_lib/webinar.js';
const valid=token=>typeof token==='string'&&/^[a-f0-9]{64}$/.test(token);
export function onRequestGet({request}){
 const token=new URL(request.url).searchParams.get('token');
 if(!valid(token))return confirmationPage({title:'That link is incomplete.',text:'Please request a fresh registration email from the webinar page.'},400);
 return confirmationPage({title:'Confirm your webinar place.',text:'Confirm your email to receive the webinar time and joining details.',token,action:'/api/webinar/registration-confirm',button:'Confirm my registration'});
}
export async function onRequestPost({request,env}){
 if(!databaseReady(env)||!env.RESEND_API_KEY||!env.WEBINAR_FROM_EMAIL||!sameOrigin(request,env))return confirmationPage({title:'Please try again shortly.',text:'Registration confirmation is temporarily unavailable.'},503);
 const token=await formToken(request).catch(()=>null);
 if(!valid(token))return confirmationPage({title:'That link is incomplete.',text:'Please request a fresh registration email.'},400);
 try{
  const lead=await rpc(env,'pact_confirm_webinar_registration',{p_hash:await hash(token)});
  if(!lead.ok)return confirmationPage({title:'This registration is no longer available.',text:'The link may have expired, the registration may have been cancelled or the webinar may have started.'},400);
  const when=new Intl.DateTimeFormat('en-CA',{dateStyle:'full',timeStyle:'long',timeZone:lead.timezone}).format(new Date(lead.starts_at));
  const cancel=`${env.WEBINAR_PUBLIC_ORIGIN}/api/webinar/registration-cancel?token=${lead.cancel_token}`;
  if(lead.receipt_pending){
   try{
    await send(env,{to:[lead.email],subject:`You're registered: ${lead.title}`,text:`Hi ${lead.name},\n\nYour free webinar registration is confirmed.\n\n${lead.title}\n${when}\n\nJoin the webinar: ${lead.join_url}\n\nCancel your registration before the webinar starts: ${cancel}\n\nThis registration does not sign you up for other marketing.`},`webinar-ticket-${lead.id}`);
    await rpc(env,'pact_webinar_registration_notified',{p_id:lead.id,p_kind:'receipt'});
   }catch{return confirmationPage({title:'Your registration is confirmed.',text:'Your joining email could not be delivered yet. Please use this confirmation link again shortly so we can retry it.'},503);}
  }
  if(lead.owner_pending&&env.WEBINAR_ADMIN_EMAIL){
   try{await send(env,{to:[env.WEBINAR_ADMIN_EMAIL],subject:`Confirmed webinar registration: ${lead.title}`,text:`Webinar: ${lead.title}\nWhen: ${when}\nName: ${lead.name}\nEmail: ${lead.email}\nPhone (optional, self-reported): ${lead.phone||'Not provided'}\n\nConfirmed registration only; attendance has not been recorded.`},`webinar-owner-${lead.id}`);await rpc(env,'pact_webinar_registration_notified',{p_id:lead.id,p_kind:'owner'});}catch{}
  }
  return confirmationPage({title:'You’re registered.',text:'Your confirmation email contains the session time, joining link and cancellation link. We look forward to seeing you.'});
 }catch{return confirmationPage({title:'Please try again shortly.',text:'Your registration confirmation could not be completed yet.'},503);}
}
