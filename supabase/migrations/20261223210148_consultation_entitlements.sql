-- Consultation records are private; only verified edge handlers may mutate them.
create schema if not exists pact_private;
create table pact_private.consultation_clients (
  id uuid primary key default gen_random_uuid(),
  user_id uuid unique,
  verified_email text not null unique check (verified_email = lower(btrim(verified_email))),
  free_state text not null default 'available' check (free_state in ('available','reserved','consumed')),
  created_at timestamptz not null default now()
);
create table pact_private.consultation_sessions (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references pact_private.consultation_clients(id),
  kind text not null default 'introduction' check (kind in ('introduction','follow_up')),
  duration_minutes integer not null default 30,
  currency text not null default 'CAD' check (currency = 'CAD'),
  amount_cents integer check (amount_cents > 0),
  status text not null default 'creating' check (status in ('creating','requested','confirmed','completed','cancelled','no_show')),
  starts_at timestamptz not null,
  cal_uid text unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((kind='introduction' and duration_minutes=30 and amount_cents is null) or (kind='follow_up' and duration_minutes=60 and amount_cents is not null))
);
create unique index one_free_consultation_per_client on pact_private.consultation_sessions(client_id)
where kind='introduction' and status <> 'cancelled';
create table pact_private.consultation_audit (
  id bigint generated always as identity primary key,
  session_id uuid not null references pact_private.consultation_sessions(id),
  actor_id uuid,
  action text not null,
  created_at timestamptz not null default now()
);
alter table pact_private.consultation_clients enable row level security;
alter table pact_private.consultation_sessions enable row level security;
alter table pact_private.consultation_audit enable row level security;
revoke all on pact_private.consultation_clients, pact_private.consultation_sessions, pact_private.consultation_audit from public, anon, authenticated;
grant usage on schema pact_private to service_role;
grant select, insert, update on pact_private.consultation_clients, pact_private.consultation_sessions to service_role;
grant select, insert on pact_private.consultation_audit to service_role;
grant usage, select on sequence pact_private.consultation_audit_id_seq to service_role;

create function public.pact_consultation_status(p_user_id uuid, p_email text) returns jsonb
language plpgsql security invoker set search_path = '' as $$
declare c pact_private.consultation_clients; rows jsonb;
begin
 select * into c from pact_private.consultation_clients where user_id=p_user_id;
 if c.id is null then
   select * into c from pact_private.consultation_clients where verified_email=lower(btrim(p_email)) for update;
   if c.id is null then return jsonb_build_object('state','available','sessions','[]'::jsonb); end if;
   if c.user_id is not null then return jsonb_build_object('state','review','sessions','[]'::jsonb); end if;
   update pact_private.consultation_clients set user_id=p_user_id where id=c.id;
 end if;
 select coalesce(jsonb_agg(jsonb_build_object('id',id,'status',status,'starts_at',starts_at,'cal_uid',cal_uid) order by created_at desc),'[]'::jsonb)
 into rows from pact_private.consultation_sessions where client_id=c.id;
 return jsonb_build_object('state',c.free_state,'sessions',rows);
end $$;

create function public.pact_reserve_introduction(p_user_id uuid,p_email text,p_start timestamptz) returns uuid
language plpgsql security invoker set search_path = '' as $$
declare c pact_private.consultation_clients; session_id uuid;
begin
 if p_email is null or btrim(p_email)='' or p_start <= now() or p_start > now()+interval '180 days' then
   raise exception 'Invalid consultation request';
 end if;
 insert into pact_private.consultation_clients(user_id,verified_email) values(p_user_id,lower(btrim(p_email))) on conflict do nothing;
 select * into c from pact_private.consultation_clients where user_id=p_user_id for update;
 if c.id is null then raise exception 'This email already has a consultation record. Contact support.'; end if;
 if c.free_state <> 'available' then raise exception 'Your introduction is already reserved or used.'; end if;
 if exists(select 1 from pact_private.consultation_clients where verified_email=lower(btrim(p_email)) and id<>c.id) then raise exception 'Consultation record needs review'; end if;
 update pact_private.consultation_clients set verified_email=lower(btrim(p_email)),free_state='reserved' where id=c.id;
 insert into pact_private.consultation_sessions(client_id,starts_at) values(c.id,p_start) returning id into session_id;
 insert into pact_private.consultation_audit(session_id,actor_id,action) values(session_id,p_user_id,'reserved');
 return session_id;
end $$;

create function public.pact_record_consultation(p_id uuid,p_status text,p_cal_uid text default null,p_start timestamptz default null,p_actor uuid default null) returns void
language plpgsql security invoker set search_path = '' as $$
declare s pact_private.consultation_sessions;
begin
 -- Lock the client before the session consistently with reservation.
 perform 1 from pact_private.consultation_clients where id=(select client_id from pact_private.consultation_sessions where id=p_id) for update;
 select * into s from pact_private.consultation_sessions where id=p_id for update;
 if s.id is null then raise exception 'Session not found'; end if;
 if s.cal_uid is not null and p_cal_uid is distinct from s.cal_uid then raise exception 'Provider booking mismatch'; end if;
 if s.status in ('completed','cancelled','no_show') then
   if p_status=s.status then return; end if;
   raise exception 'Terminal session requires staff review';
 end if;
 if p_status not in ('requested','confirmed','cancelled','completed','no_show') then raise exception 'Invalid status'; end if;
 if p_status in ('completed','no_show') and (p_actor is null or s.status<>'confirmed' or s.starts_at+interval '30 minutes'>now()) then raise exception 'Attendance requires staff and an ended confirmed session'; end if;
 if p_status='requested' and s.status='confirmed' then return; end if;
 if p_status=s.status and coalesce(p_start,s.starts_at)=s.starts_at and coalesce(p_cal_uid,s.cal_uid)=s.cal_uid then return; end if;
 if p_status<>'cancelled' and coalesce(p_cal_uid,s.cal_uid) is null then raise exception 'Provider booking required'; end if;
 update pact_private.consultation_sessions set status=p_status,cal_uid=coalesce(p_cal_uid,cal_uid),starts_at=coalesce(p_start,starts_at),updated_at=now() where id=p_id;
 if p_status='completed' then
   update pact_private.consultation_clients set free_state='consumed' where id=s.client_id;
 elsif p_status='cancelled' then
   update pact_private.consultation_clients set free_state='available' where id=s.client_id and free_state='reserved';
 end if;
 insert into pact_private.consultation_audit(session_id,actor_id,action) values(p_id,p_actor,p_status);
end $$;

create function public.pact_consultation_staff_list() returns jsonb
language sql security invoker set search_path = '' as $$
 select coalesce(jsonb_agg(jsonb_build_object('id',s.id,'email',c.verified_email,'status',s.status,'starts_at',s.starts_at,'cal_uid',s.cal_uid) order by s.created_at desc),'[]'::jsonb)
 from (select * from pact_private.consultation_sessions order by created_at desc limit 100) s join pact_private.consultation_clients c on c.id=s.client_id;
$$;
revoke all on function public.pact_consultation_status(uuid,text), public.pact_reserve_introduction(uuid,text,timestamptz),public.pact_record_consultation(uuid,text,text,timestamptz,uuid),public.pact_consultation_staff_list() from public,anon,authenticated;
grant execute on function public.pact_consultation_status(uuid,text), public.pact_reserve_introduction(uuid,text,timestamptz),public.pact_record_consultation(uuid,text,text,timestamptz,uuid),public.pact_consultation_staff_list() to service_role;

-- Rescheduling changes provider IDs without releasing or issuing another credit.
create function public.pact_reschedule_consultation(p_id uuid,p_old_uid text,p_new_uid text,p_start timestamptz) returns void
language plpgsql security invoker set search_path = '' as $$
declare s pact_private.consultation_sessions;
begin
 select * into s from pact_private.consultation_sessions where id=p_id for update;
 if s.cal_uid=p_new_uid then return; end if;
 if s.cal_uid is distinct from p_old_uid or s.status not in ('requested','confirmed') or p_new_uid is null or p_start is null then raise exception 'Reschedule needs review'; end if;
 update pact_private.consultation_sessions set cal_uid=p_new_uid,starts_at=p_start,status='requested',updated_at=now() where id=p_id;
 insert into pact_private.consultation_audit(session_id,action) values(p_id,'rescheduled');
end $$;
-- Backfill existing Cal appointments by verified provider email before launch.
create function public.pact_import_consultation(p_email text,p_cal_uid text,p_start timestamptz,p_actor uuid) returns uuid
language plpgsql security invoker set search_path = '' as $$
declare cid uuid; sid uuid;
begin
 if p_actor is null or p_email is null or p_cal_uid is null or p_start is null then raise exception 'Invalid historical booking'; end if;
 insert into pact_private.consultation_clients(verified_email) values(lower(btrim(p_email))) on conflict do nothing;
 select id into cid from pact_private.consultation_clients where verified_email=lower(btrim(p_email)) for update;
 select id into sid from pact_private.consultation_sessions where cal_uid=p_cal_uid and client_id=cid;
 if sid is not null then return sid; end if;
 if exists(select 1 from pact_private.consultation_sessions where client_id=cid and status<>'cancelled') then raise exception 'Existing introduction needs review'; end if;
 insert into pact_private.consultation_sessions(client_id,starts_at,cal_uid,status) values(cid,p_start,p_cal_uid,'confirmed') returning id into sid;
 update pact_private.consultation_clients set free_state='reserved' where id=cid;
 insert into pact_private.consultation_audit(session_id,actor_id,action) values(sid,p_actor,'imported');
 return sid;
end $$;
revoke all on function public.pact_reschedule_consultation(uuid,text,text,timestamptz),public.pact_import_consultation(text,text,timestamptz,uuid) from public,anon,authenticated;
grant execute on function public.pact_reschedule_consultation(uuid,text,text,timestamptz),public.pact_import_consultation(text,text,timestamptz,uuid) to service_role;

create function public.pact_consultation_totals() returns jsonb
language sql security invoker set search_path = '' as $$
 select jsonb_build_object('clients_consulted',count(distinct client_id) filter(where status='completed'),'completed',count(*) filter(where status='completed'),'reserved',count(*) filter(where status in ('creating','requested','confirmed')),'no_shows',count(*) filter(where status='no_show')) from pact_private.consultation_sessions;
$$;
revoke all on function public.pact_consultation_totals() from public,anon,authenticated;
grant execute on function public.pact_consultation_totals() to service_role;
