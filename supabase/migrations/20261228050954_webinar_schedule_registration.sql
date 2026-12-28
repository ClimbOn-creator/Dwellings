-- The schedule and registrations are private. Only a narrow aggregate is public.
create table pact_private.public_webinars (
 id uuid primary key default gen_random_uuid(),
 title text not null check(length(btrim(title)) between 1 and 160),
 starts_at timestamptz not null,
 ends_at timestamptz not null check(ends_at>starts_at),
 timezone text not null default 'UTC',
 join_url text not null default '' check(join_url='' or join_url ~ '^https://[^[:space:]]+$'),
 status text not null default 'draft' check(status in ('draft','scheduled','completed','cancelled')),
 created_at timestamptz not null default now(),
 check(status<>'completed' or ends_at<=now())
);
create table pact_private.webinar_registrations (
 id uuid primary key default gen_random_uuid(),
 webinar_id uuid not null references pact_private.public_webinars(id),
 email text not null check(email=lower(btrim(email)) and length(email)<=254),
 name text not null check(length(btrim(name)) between 1 and 100),
 phone text not null default '' check(length(phone)<=40),
 status text not null default 'pending' check(status in ('pending','confirmed','cancelled')),
 token_hash text not null unique check(token_hash ~ '^[a-f0-9]{64}$'),
 cancel_hash text not null unique check(cancel_hash ~ '^[a-f0-9]{64}$'),
 cancel_token text not null check(cancel_token ~ '^[a-f0-9]{64}$'),
 expires_at timestamptz not null default now()+interval '24 hours',
 requested_at timestamptz not null default now(),
 confirmed_at timestamptz,
 receipt_sent_at timestamptz,
 owner_notified_at timestamptz,
 attended boolean not null default false,
 attendance_recorded_at timestamptz,
 created_at timestamptz not null default now(),
 unique(webinar_id,email)
);
alter table pact_private.public_webinars enable row level security;
alter table pact_private.webinar_registrations enable row level security;
revoke all on pact_private.public_webinars,pact_private.webinar_registrations from public,anon,authenticated;
grant select,insert,update on pact_private.public_webinars,pact_private.webinar_registrations to service_role;

-- Deliberate public aggregate: no contacts, registration IDs or joining links.
-- The privileged function stays outside the exposed API schema.
create function pact_private.webinar_public_snapshot() returns jsonb
language sql security definer set search_path='' as $$
 select jsonb_build_object(
 'webinars_offered',(select count(*) from pact_private.public_webinars where status='completed'),
 'people_helped',(select count(distinct r.email) from pact_private.webinar_registrations r join pact_private.public_webinars w on w.id=r.webinar_id where r.attended and r.status='confirmed' and w.status='completed'),
 'next',(select jsonb_build_object('id',w.id,'title',w.title,'starts_at',w.starts_at,'ends_at',w.ends_at,'schedule_label',to_char(w.starts_at at time zone w.timezone,'FMDay, FMMonth DD, YYYY "at" FMHH12:MI AM')||' ('||w.timezone||')') from pact_private.public_webinars w where w.status='scheduled' and w.starts_at>now() order by w.starts_at,w.id limit 1)
 );
$$;
revoke all on function pact_private.webinar_public_snapshot() from public;
grant usage on schema pact_private to anon,authenticated;
grant execute on function pact_private.webinar_public_snapshot() to anon,authenticated,service_role;
create function public.pact_public_webinar_snapshot() returns jsonb
language sql security invoker set search_path='' as $$ select pact_private.webinar_public_snapshot(); $$;
revoke all on function public.pact_public_webinar_snapshot() from public;
grant execute on function public.pact_public_webinar_snapshot() to anon,authenticated,service_role;

create function public.pact_save_public_webinar(p_id uuid,p_title text,p_start timestamptz,p_end timestamptz,p_timezone text,p_join_url text,p_status text) returns uuid
language plpgsql security invoker set search_path='' as $$
declare eid uuid;
begin
 if not exists(select 1 from pg_timezone_names where name=p_timezone) then raise exception 'Use a valid IANA timezone';end if;
 if p_status='scheduled' and (p_join_url is null or p_join_url='') then raise exception 'Joining link required before registration opens';end if;
 if p_id is null then
  insert into pact_private.public_webinars(title,starts_at,ends_at,timezone,join_url,status) values(btrim(p_title),p_start,p_end,p_timezone,coalesce(p_join_url,''),p_status) returning id into eid;
 else
  -- A separate notification/reconfirmation flow is required for material changes.
  if exists(select 1 from pact_private.webinar_registrations where webinar_id=p_id and status='confirmed') and exists(select 1 from pact_private.public_webinars where id=p_id and (starts_at is distinct from p_start or ends_at is distinct from p_end or timezone is distinct from p_timezone or join_url is distinct from p_join_url or (status='scheduled' and p_status='cancelled'))) then raise exception 'Registered attendees need a notification flow before changing this event';end if;
  update pact_private.public_webinars set title=btrim(p_title),starts_at=p_start,ends_at=p_end,timezone=p_timezone,join_url=coalesce(p_join_url,''),status=p_status where id=p_id returning id into eid;
  if eid is null then raise exception 'Webinar not found';end if;
 end if;
 return eid;
end $$;
create function public.pact_request_webinar_registration(p_webinar uuid,p_email text,p_name text,p_phone text,p_token_hash text,p_cancel_hash text,p_cancel_token text,p_ip_key text,p_email_key text) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare e pact_private.public_webinars; r pact_private.webinar_registrations; n integer;
begin
 select * into e from pact_private.public_webinars where id=p_webinar for share;
 if e.id is null or e.status<>'scheduled' or e.starts_at<=now() then raise exception 'Registration is closed for this webinar';end if;
 if p_email is null or p_name is null or length(btrim(p_name)) not between 1 and 100 or length(p_email)>254 or p_email !~ '^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$' or length(coalesce(p_phone,''))>40 then raise exception 'Invalid registration details';end if;
 if p_ip_key is null or p_email_key is null or p_ip_key !~ '^[a-f0-9]{64}$' or p_email_key !~ '^[a-f0-9]{64}$' then raise exception 'Invalid request';end if;
 insert into pact_private.webinar_request_limits(key,bucket) values('ip:'||p_ip_key,date_trunc('hour',now())) on conflict(key,bucket) do update set hits=pact_private.webinar_request_limits.hits+1 returning hits into n;
 if n>20 then return jsonb_build_object('send',false,'limited',true);end if;
 insert into pact_private.webinar_request_limits(key,bucket) values('email:'||p_email_key,date_trunc('day',now())) on conflict(key,bucket) do update set hits=pact_private.webinar_request_limits.hits+1 returning hits into n;
 if n>3 then return jsonb_build_object('send',false,'limited',true);end if;
 insert into pact_private.webinar_registrations(webinar_id,email,name,phone,token_hash,cancel_hash,cancel_token) values(p_webinar,lower(btrim(p_email)),btrim(p_name),coalesce(p_phone,''),p_token_hash,p_cancel_hash,p_cancel_token) on conflict(webinar_id,email) do nothing returning * into r;
 if r.id is null then
  select * into r from pact_private.webinar_registrations where webinar_id=p_webinar and email=lower(btrim(p_email)) for update;
  if r.status='confirmed' or (r.status='pending' and r.requested_at>now()-interval '10 minutes') then return jsonb_build_object('send',false);end if;
  update pact_private.webinar_registrations set name=btrim(p_name),phone=coalesce(p_phone,''),token_hash=p_token_hash,status='pending',expires_at=now()+interval '24 hours',requested_at=now(),confirmed_at=null,receipt_sent_at=null,owner_notified_at=null where id=r.id;
 end if;
 return jsonb_build_object('send',true,'id',r.id,'title',e.title,'starts_at',e.starts_at,'ends_at',e.ends_at,'timezone',e.timezone);
end $$;
create function public.pact_webinar_registration_delivery_failed(p_id uuid,p_hash text) returns void
language sql security invoker set search_path='' as $$ update pact_private.webinar_registrations set requested_at=now()-interval '11 minutes' where id=p_id and token_hash=p_hash and status='pending'; $$;
create function public.pact_confirm_webinar_registration(p_hash text) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare r pact_private.webinar_registrations; e pact_private.public_webinars;
begin
 select * into r from pact_private.webinar_registrations where token_hash=p_hash for update;
 if r.id is null or r.status='cancelled' then return jsonb_build_object('ok',false);end if;
 select * into e from pact_private.public_webinars where id=r.webinar_id;
 if e.status<>'scheduled' or e.ends_at<=now() or (r.status='pending' and (r.expires_at<now() or e.starts_at<=now())) then return jsonb_build_object('ok',false);end if;
 if r.status='pending' then update pact_private.webinar_registrations set status='confirmed',confirmed_at=now() where id=r.id;end if;
 return jsonb_build_object('ok',true,'id',r.id,'name',r.name,'email',r.email,'phone',r.phone,'title',e.title,'starts_at',e.starts_at,'ends_at',e.ends_at,'timezone',e.timezone,'join_url',e.join_url,'cancel_token',r.cancel_token,'receipt_pending',r.receipt_sent_at is null,'owner_pending',r.owner_notified_at is null);
end $$;
create function public.pact_webinar_registration_notified(p_id uuid,p_kind text) returns void
language plpgsql security invoker set search_path='' as $$
begin
 if p_kind='receipt' then update pact_private.webinar_registrations set receipt_sent_at=now() where id=p_id and status='confirmed';
 elsif p_kind='owner' then update pact_private.webinar_registrations set owner_notified_at=now() where id=p_id and status='confirmed';
 else raise exception 'Invalid notification kind';end if;
end $$;
create function public.pact_cancel_webinar_registration(p_hash text) returns boolean
language plpgsql security invoker set search_path='' as $$
declare r pact_private.webinar_registrations;
begin
 select * into r from pact_private.webinar_registrations where cancel_hash=p_hash for update;
 if r.id is null then return false;end if;
 if r.status='cancelled' then return true;end if;
 if exists(select 1 from pact_private.public_webinars where id=r.webinar_id and starts_at<=now()) then return false;end if;
 update pact_private.webinar_registrations set status='cancelled' where id=r.id;
 return true;
end $$;
create function public.pact_record_webinar_attendance(p_registration uuid,p_attended boolean) returns void
language plpgsql security invoker set search_path='' as $$
begin
 if not exists(select 1 from pact_private.webinar_registrations r join pact_private.public_webinars w on w.id=r.webinar_id where r.id=p_registration and r.status='confirmed' and w.status='completed' and w.ends_at<=now()) then raise exception 'Attendance requires a confirmed registration and completed webinar';end if;
 update pact_private.webinar_registrations set attended=p_attended,attendance_recorded_at=now() where id=p_registration;
end $$;
revoke all on function public.pact_save_public_webinar(uuid,text,timestamptz,timestamptz,text,text,text),public.pact_request_webinar_registration(uuid,text,text,text,text,text,text,text,text),public.pact_webinar_registration_delivery_failed(uuid,text),public.pact_confirm_webinar_registration(text),public.pact_webinar_registration_notified(uuid,text),public.pact_cancel_webinar_registration(text),public.pact_record_webinar_attendance(uuid,boolean) from public,anon,authenticated;
grant execute on function public.pact_save_public_webinar(uuid,text,timestamptz,timestamptz,text,text,text),public.pact_request_webinar_registration(uuid,text,text,text,text,text,text,text,text),public.pact_webinar_registration_delivery_failed(uuid,text),public.pact_confirm_webinar_registration(text),public.pact_webinar_registration_notified(uuid,text),public.pact_cancel_webinar_registration(text),public.pact_record_webinar_attendance(uuid,boolean) to service_role;
