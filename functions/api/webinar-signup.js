import { json } from '../_lib/security.js';
import {configured,newToken,hash,rateKey,rpc,send,smallJSON,sameOrigin,responseError} from '../_lib/webinar.js';
export function onRequestGet({request,env}) {return json({available:configured(env)&&Boolean(request)&&new URL(request.url).origin===env.WEBINAR_PUBLIC_ORIGIN});}
export async function onRequestPost({request,env}) {
 if(!configured(env))return responseError();
 if(!sameOrigin(request,env))return json({error:'Open the signup form on Pact.'},403);
 let body;try{body=await smallJSON(request);}catch{return json({error:'Check your signup details.'},400);}
 if(!body||typeof body!=='object'||Array.isArray(body))return json({error:'Check your signup details.'},400);
 if(body.website)return json({status:'check_email'},202); // Honeypot, no email sent.
 const name=typeof body.name==='string'?body.name.trim():'';
 const email=typeof body.email==='string'?body.email.trim().toLowerCase():'';
 const phone=typeof body.phone==='string'?body.phone.trim():'';
 if(body.consent!==true||!name||name.length>100||!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)||email.length>254||phone.length>40)return json({error:'Check your details and email permission.'},400);
 const ip=request.headers.get('cf-connecting-ip');if(!ip)return responseError();
 const token=newToken(),unsubscribe=newToken(),tokenHash=await hash(token);
 try{
  const row=await rpc(env,'pact_request_webinar_updates',{p_email:email,p_name:name,p_phone:phone,p_token_hash:tokenHash,p_unsubscribe_hash:await hash(unsubscribe),p_unsubscribe_token:unsubscribe,p_ip_key:await rateKey(`ip:${ip}`,env.WEBINAR_TOKEN_SECRET),p_email_key:await rateKey(`email:${email}`,env.WEBINAR_TOKEN_SECRET)});
  if(row.limited)return json({error:'Please wait before requesting another email.'},429);
  if(row.send){
   const link=`${env.WEBINAR_PUBLIC_ORIGIN}/api/webinar/confirm?token=${token}`;
   const optout=`${env.WEBINAR_PUBLIC_ORIGIN}/api/webinar/unsubscribe?token=${row.unsubscribe_token}`;
   try{await send(env,{to:[email],subject:'Confirm your Pact webinar updates',text:`Confirm that you would like updates about Pact's free webinars, held six times a year.\n\n${link}\n\nThis confirmation link expires in 24 hours. This is an updates list, not an event reservation. If you did not request this, ignore this message.\n\nStop these updates: ${optout}`},`webinar-confirm-${tokenHash}`);}
   catch(e){await rpc(env,'pact_webinar_delivery_failed',{p_id:row.id,p_token_hash:tokenHash});throw e;}
  }
  return json({status:'check_email'},202);
 }catch{return responseError();}
}
