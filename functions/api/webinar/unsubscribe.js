import {databaseReady,hash,formToken,rpc,sameOrigin,confirmationPage} from '../../_lib/webinar.js';
const valid=token=>typeof token==='string'&&/^[a-f0-9]{64}$/.test(token);
export function onRequestGet({request}) {
 const token=new URL(request.url).searchParams.get('token');
 if(!valid(token))return confirmationPage({title:'That link is incomplete.',text:'Please use the unsubscribe link in your webinar email.'},400);
 return confirmationPage({title:'Stop webinar updates?',text:'This changes only your Pactus webinar updates. Your account and other services stay as they are.',token,action:'/api/webinar/unsubscribe',button:'Unsubscribe from webinar updates'});
}
export async function onRequestPost({request,env}) {
 if(!databaseReady(env)||!sameOrigin(request,env))return confirmationPage({title:'Please try again shortly.',text:'Unsubscribe is temporarily unavailable.'},503);
 const token=await formToken(request).catch(()=>null);
 if(!valid(token))return confirmationPage({title:'That link is incomplete.',text:'Please use the unsubscribe link in your webinar email.'},400);
 try{await rpc(env,'pact_unsubscribe_webinar_updates',{p_hash:await hash(token)});return confirmationPage({title:'Webinar updates stopped.',text:'You will not receive further webinar updates from this signup.'});}
 catch{return confirmationPage({title:'Please try again shortly.',text:'Your unsubscribe request could not be completed yet.'},503);}
}
