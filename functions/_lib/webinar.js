import { json, serviceRequest } from './security.js';
const encoder = new TextEncoder();
export const databaseReady = env => Boolean(env.SUPABASE_URL && env.SUPABASE_SERVICE_ROLE_KEY && /^https:\/\/[^/]+$/.test(env.WEBINAR_PUBLIC_ORIGIN || ''));
export const configured = env => env.WEBINAR_SIGNUP_ENABLED === 'true' && Boolean(env.SUPABASE_URL && env.SUPABASE_SERVICE_ROLE_KEY && env.RESEND_API_KEY && env.WEBINAR_FROM_EMAIL && env.WEBINAR_TOKEN_SECRET?.length >= 32 && /^https:\/\/[^/]+$/.test(env.WEBINAR_PUBLIC_ORIGIN || ''));
export const hex = bytes => Array.from(new Uint8Array(bytes), b => b.toString(16).padStart(2,'0')).join('');
export const newToken = () => hex(crypto.getRandomValues(new Uint8Array(32)));
export const hash = async value => hex(await crypto.subtle.digest('SHA-256',encoder.encode(value)));
export async function rateKey(value, secret) {
 const key=await crypto.subtle.importKey('raw',encoder.encode(secret),{name:'HMAC',hash:'SHA-256'},false,['sign']);
 return hex(await crypto.subtle.sign('HMAC',key,encoder.encode(value)));
}
export async function rpc(env,name,body) {
 const r=await serviceRequest(env,`rpc/${name}`,{method:'POST',body:JSON.stringify(body)});
 if(!r.ok) throw Error('Webinar records unavailable');
 return r.status===204?null:r.json();
}
export async function send(env,payload,key) {
 const r=await fetch('https://api.resend.com/emails',{method:'POST',headers:{authorization:`Bearer ${env.RESEND_API_KEY}`,'content-type':'application/json','Idempotency-Key':key},body:JSON.stringify({from:env.WEBINAR_FROM_EMAIL,...(env.WEBINAR_REPLY_TO?{reply_to:env.WEBINAR_REPLY_TO}:{}),...payload}),signal:AbortSignal.timeout(10000)});
 if(!r.ok)throw Error('Email unavailable');
}
async function smallText(request) {
 const reader=request.body?.getReader();if(!reader)throw Error('Missing request');
 let size=0;const chunks=[];
 while(true){const {done,value}=await reader.read();if(done)break;size+=value.length;if(size>4096){await reader.cancel();throw Error('Request too large');}chunks.push(value);}
 const bytes=new Uint8Array(size);let offset=0;for(const chunk of chunks){bytes.set(chunk,offset);offset+=chunk.length;}
 return new TextDecoder().decode(bytes);
}
export async function smallJSON(request){return JSON.parse(await smallText(request));}
export async function formToken(request){if(!request.headers.get('content-type')?.startsWith('application/x-www-form-urlencoded'))return null;return new URLSearchParams(await smallText(request)).get('token');}
export function sameOrigin(request,env){return new URL(request.url).origin===env.WEBINAR_PUBLIC_ORIGIN&&request.headers.get('origin')===env.WEBINAR_PUBLIC_ORIGIN;}
export function responseError(){return json({error:'Your request could not be sent. Please try again shortly.'},503);}
const escape = v => String(v).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
export function confirmationPage({title,text,token,action,button},status=200) {
 const form=token?`<form method="post" action="${escape(action)}"><input type="hidden" name="token" value="${escape(token)}"><button type="submit">${escape(button)}</button></form>`:'';
 return new Response(`<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>${escape(title)} | Pactus</title><style>body{font:18px/1.6 system-ui;color:#102332;background:#e7f3f6;margin:0;padding:8vh 24px}main{max-width:620px;margin:auto}h1{font-size:36px;line-height:1.2}button,a{font:inherit}button{background:#102332;color:white;border:0;border-radius:28px;padding:14px 24px}a{color:#0d657a}</style><main><p>PACTUS</p><h1>${escape(title)}</h1><p>${escape(text)}</p>${form}<p><a href="/?module=webinars">Back to webinars</a></p></main></html>`,{status,headers:{'content-type':'text/html; charset=utf-8','cache-control':'no-store','referrer-policy':'no-referrer','x-robots-tag':'noindex, nofollow','content-security-policy':"default-src 'none'; style-src 'unsafe-inline'; form-action 'self'; base-uri 'none'; frame-ancestors 'none'"}});
}
