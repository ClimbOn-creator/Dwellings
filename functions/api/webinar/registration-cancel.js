import {databaseReady,hash,formToken,rpc,sameOrigin,confirmationPage} from '../../_lib/webinar.js';
const valid=token=>typeof token==='string'&&/^[a-f0-9]{64}$/.test(token);
export function onRequestGet({request}){
 const token=new URL(request.url).searchParams.get('token');
 if(!valid(token))return confirmationPage({title:'That link is incomplete.',text:'Please use the cancellation link in your registration email.'},400);
 return confirmationPage({title:'Cancel your webinar registration?',text:'This cancels only this webinar registration.',token,action:'/api/webinar/registration-cancel',button:'Cancel my registration'});
}
export async function onRequestPost({request,env}){
 if(!databaseReady(env)||!sameOrigin(request,env))return confirmationPage({title:'Please try again shortly.',text:'Cancellation is temporarily unavailable.'},503);
 const token=await formToken(request).catch(()=>null);
 if(!valid(token))return confirmationPage({title:'That link is incomplete.',text:'Please use the cancellation link in your email.'},400);
 try{
  const ok=await rpc(env,'pact_cancel_webinar_registration',{p_hash:await hash(token)});
  return ok?confirmationPage({title:'Your registration is cancelled.',text:'You can return to the webinar page to explore another session.'}):confirmationPage({title:'This registration cannot be cancelled here.',text:'The link may be invalid or the webinar may already have started.'},400);
 }catch{return confirmationPage({title:'Please try again shortly.',text:'Your cancellation could not be completed yet.'},503);}
}
