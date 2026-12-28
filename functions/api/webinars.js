import {json} from '../_lib/security.js';
export async function onRequestGet({env}){
 if(!env.SUPABASE_URL||!env.SUPABASE_PUBLISHABLE_KEY)return json({error:'The webinar schedule is temporarily unavailable.'},503);
 try{
  const r=await fetch(`${env.SUPABASE_URL}/rest/v1/rpc/pact_public_webinar_snapshot`,{method:'POST',headers:{apikey:env.SUPABASE_PUBLISHABLE_KEY,'content-type':'application/json'},body:'{}'});
  if(!r.ok)throw Error('Unavailable');return json(await r.json());
 }catch{return json({error:'The webinar schedule is temporarily unavailable.'},503);}
}
