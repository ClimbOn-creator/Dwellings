-- Private, confirmed interest in the free six-times-a-year webinar series.
create schema if not exists pact_private;
create table pact_private.webinar_updates (
 id uuid primary key default gen_random_uuid(),
 email text not null unique check(email=lower(btrim(email)) and length(email)<=254),
 name text not null check(length(name) between 1 and 100),
 phone text not null default '' check(length(phone)<=40),
 status text not null default 'pending' check(status in ('pending','confirmed','unsubscribed')),
 token_hash text not null unique check(token_hash ~ '^[a-f0-9]{64}$'),
 unsubscribe_hash text not null unique check(unsubscribe_hash ~ '^[a-f0-9]{64}$'),
 unsubscribe_token text not null check(unsubscribe_token ~ '^[a-f0-9]{64}$'),
 token_expires_at timestamptz not null,
 requested_at timestamptz not null default now(),
 confirmed_at timestamptz,
 consent_version text not null default 'webinar-updates-v1',
 created_at timestamptz not null default now()
);
create table pact_private.webinar_request_limits (
 key text not null, bucket timestamptz not null, hits integer not null default 1,
 primary key(key,bucket)
);
alter table pact_private.webinar_updates enable row level security;
alter table pact_private.webinar_request_limits enable row level security;
revoke all on pact_private.webinar_updates,pact_private.webinar_request_limits from public,anon,authenticated;
grant usage on schema pact_private to service_role;
grant select,insert,update on pact_private.webinar_updates,pact_private.webinar_request_limits to service_role;

create function public.pact_request_webinar_updates(p_email text,p_name text,p_phone text,p_token_hash text,p_unsubscribe_hash text,p_unsubscribe_token text,p_ip_key text,p_email_key text) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare lead pact_private.webinar_updates; n integer;
begin
 if p_email is null or p_name is null or length(btrim(p_name)) not between 1 and 100 or length(p_email)>254 or p_email !~ '^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$' or length(coalesce(p_phone,''))>40
 or p_token_hash is null or p_unsubscribe_hash is null or p_unsubscribe_token is null or p_unsubscribe_token !~ '^[a-f0-9]{64}$' or p_ip_key is null or p_email_key is null
 or p_token_hash !~ '^[a-f0-9]{64}$' or p_unsubscribe_hash !~ '^[a-f0-9]{64}$' or p_ip_key !~ '^[a-f0-9]{64}$' or p_email_key !~ '^[a-f0-9]{64}$'
 then raise exception 'Invalid webinar request'; end if;
 insert into pact_private.webinar_request_limits(key,bucket) values('ip:'||p_ip_key,date_trunc('hour',now()))
 on conflict(key,bucket) do update set hits=pact_private.webinar_request_limits.hits+1 returning hits into n;
 if n>20 then return jsonb_build_object('send',false,'limited',true); end if;
 insert into pact_private.webinar_request_limits(key,bucket) values('email:'||p_email_key,date_trunc('day',now()))
 on conflict(key,bucket) do update set hits=pact_private.webinar_request_limits.hits+1 returning hits into n;
 if n>3 then return jsonb_build_object('send',false,'limited',true); end if;
 insert into pact_private.webinar_updates(email,name,phone,token_hash,unsubscribe_hash,unsubscribe_token,token_expires_at)
 values(lower(btrim(p_email)),btrim(p_name),coalesce(p_phone,''),p_token_hash,p_unsubscribe_hash,p_unsubscribe_token,now()+interval '24 hours')
 on conflict(email) do nothing returning * into lead;
 if lead.id is not null then return jsonb_build_object('send',true,'id',lead.id,'unsubscribe_token',lead.unsubscribe_token); end if;
 select * into lead from pact_private.webinar_updates where email=lower(btrim(p_email)) for update;
 if lead.status='confirmed' or lead.requested_at>now()-interval '10 minutes' then return jsonb_build_object('send',false); end if;
 update pact_private.webinar_updates set name=btrim(p_name),phone=coalesce(p_phone,''),status='pending',token_hash=p_token_hash,token_expires_at=now()+interval '24 hours',requested_at=now(),confirmed_at=null where id=lead.id;
 return jsonb_build_object('send',true,'id',lead.id,'unsubscribe_token',lead.unsubscribe_token);
end $$;

create function public.pact_webinar_delivery_failed(p_id uuid,p_token_hash text) returns void
language sql security invoker set search_path='' as $$
 update pact_private.webinar_updates set requested_at=now()-interval '11 minutes'
 where id=p_id and token_hash=p_token_hash and status='pending';
$$;
create function public.pact_confirm_webinar_updates(p_hash text) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare lead pact_private.webinar_updates;
begin
 select * into lead from pact_private.webinar_updates where token_hash=p_hash for update;
 if lead.id is null or lead.status='unsubscribed' then return jsonb_build_object('ok',false); end if;
 if lead.status='confirmed' then return jsonb_build_object('ok',true,'new',false); end if;
 if lead.token_expires_at<now() then return jsonb_build_object('ok',false); end if;
 update pact_private.webinar_updates set status='confirmed',confirmed_at=now() where id=lead.id;
 return jsonb_build_object('ok',true,'new',true,'id',lead.id,'name',lead.name,'email',lead.email,'phone',lead.phone);
end $$;
create function public.pact_unsubscribe_webinar_updates(p_hash text) returns void
language sql security invoker set search_path='' as $$
 update pact_private.webinar_updates set status='unsubscribed' where unsubscribe_hash=p_hash;
$$;
revoke all on function public.pact_request_webinar_updates(text,text,text,text,text,text,text,text),public.pact_webinar_delivery_failed(uuid,text),public.pact_confirm_webinar_updates(text),public.pact_unsubscribe_webinar_updates(text) from public,anon,authenticated;
grant execute on function public.pact_request_webinar_updates(text,text,text,text,text,text,text,text),public.pact_webinar_delivery_failed(uuid,text),public.pact_confirm_webinar_updates(text),public.pact_unsubscribe_webinar_updates(text) to service_role;
