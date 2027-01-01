-- Admin-only management. Existing events, registrations and published copy survive.
alter table pact_private.public_webinars add column revision integer not null default 1;
create function pact_private.webinar_revision() returns trigger language plpgsql set search_path='' as $$
begin new.revision:=old.revision+1; return new; end $$;
create trigger webinar_revision before update on pact_private.public_webinars for each row execute function pact_private.webinar_revision();
revoke all on function pact_private.webinar_revision() from public,anon,authenticated;
create table pact_private.webinar_admin_audit (
 id bigint generated always as identity primary key,
 actor_id uuid not null,
 action text not null,
 webinar_id uuid not null references pact_private.public_webinars(id),
 registration_id uuid references pact_private.webinar_registrations(id),
 attended boolean,
 created_at timestamptz not null default now()
);
alter table pact_private.webinar_admin_audit enable row level security;
revoke all on pact_private.webinar_admin_audit from public,anon,authenticated;
grant select on pact_private.webinar_admin_audit to service_role;

create function pact_private.manage_webinars(p_action text,p_data jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare eid uuid; rid uuid; e pact_private.public_webinars; r pact_private.webinar_registrations;
 result jsonb; query_text text; page_offset integer; zone text; start_time timestamptz; end_time timestamptz; desired boolean;
begin
 if auth.uid() is null or not public.is_affinity_admin() then raise exception 'Pact administrator access required' using errcode='42501';end if;
 if p_data is null or jsonb_typeof(p_data)<>'object' or octet_length(p_data::text)>8192 then raise exception 'Invalid management request';end if;
 if p_action='overview' then
  select coalesce(jsonb_agg(item order by starts_at desc),'[]'::jsonb) into result from (
   select w.starts_at,jsonb_build_object('id',w.id,'title',w.title,'starts_at',w.starts_at,'ends_at',w.ends_at,'timezone',w.timezone,'join_url',w.join_url,'status',w.status,'revision',w.revision,
    'start_local',to_char(w.starts_at at time zone w.timezone,'YYYY-MM-DD HH24:MI'),
    'end_local',to_char(w.ends_at at time zone w.timezone,'YYYY-MM-DD HH24:MI'),
    'confirmed',(select count(*) from pact_private.webinar_registrations where webinar_id=w.id and status='confirmed'),
    'pending',(select count(*) from pact_private.webinar_registrations where webinar_id=w.id and status='pending'),
    'attended',(select count(*) from pact_private.webinar_registrations where webinar_id=w.id and status='confirmed' and attended)) as item
   from pact_private.public_webinars w order by w.starts_at desc,w.id limit 200
  ) events;
  return jsonb_build_object('events',result,'totals',pact_private.webinar_public_snapshot());
 elsif p_action='registrations' then
  eid:=(p_data->>'webinar_id')::uuid;
  if not exists(select 1 from pact_private.public_webinars where id=eid) then raise exception 'Webinar not found';end if;
  query_text:=btrim(coalesce(p_data->>'query',''));
  if length(query_text)>100 then raise exception 'Search is too long';end if;
  page_offset:=coalesce((p_data->>'offset')::integer,0);
  if page_offset<0 or page_offset>100000 then raise exception 'Invalid page';end if;
  -- Literal substring search; wildcard characters are not special.
  select jsonb_build_object('total',count(*)) into result from pact_private.webinar_registrations where webinar_id=eid and (query_text='' or position(lower(query_text) in lower(name||' '||email||' '||phone))>0);
  return result||jsonb_build_object('rows',(select coalesce(jsonb_agg(item order by created_at,id),'[]'::jsonb) from (
   select created_at,id,jsonb_build_object('id',id,'name',name,'email',email,'phone',phone,'status',status,'attended',attended,'attendance_recorded_at',attendance_recorded_at,'confirmed_at',confirmed_at) item
   from pact_private.webinar_registrations where webinar_id=eid and (query_text='' or position(lower(query_text) in lower(name||' '||email||' '||phone))>0)
   order by created_at,id limit 50 offset page_offset
  ) page));
 elsif p_action='save' then
  eid:=nullif(p_data->>'id','')::uuid; zone:=p_data->>'timezone';
  if not exists(select 1 from pg_timezone_names where name=zone) then raise exception 'Choose a valid IANA time zone';end if;
  if coalesce(p_data->>'start_local','') !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}$' or coalesce(p_data->>'end_local','') !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}$' then raise exception 'Use a date and time for both start and end';end if;
  start_time:=(p_data->>'start_local')::timestamp at time zone zone;
  end_time:=(p_data->>'end_local')::timestamp at time zone zone;
  if to_char(start_time at time zone zone,'YYYY-MM-DD HH24:MI')<>p_data->>'start_local' or to_char(end_time at time zone zone,'YYYY-MM-DD HH24:MI')<>p_data->>'end_local' then raise exception 'This local time does not exist because the clocks change. Choose another time or UTC';end if;
  if p_data->>'status'='scheduled' and start_time<=now() then raise exception 'Choose a future start time to schedule a webinar';end if;
  if eid is not null then
   select * into e from pact_private.public_webinars where id=eid for update;
   if e.id is null then raise exception 'Webinar not found';end if;
   if e.revision is distinct from (p_data->>'revision')::integer then raise exception 'This webinar changed. Reload before saving';end if;
   if e.status in ('completed','cancelled') and p_data->>'status'<>e.status then raise exception 'Completed or cancelled webinars cannot be reopened';end if;
   if exists(select 1 from pact_private.webinar_registrations where webinar_id=eid and status='confirmed') and (e.title is distinct from btrim(p_data->>'title') or p_data->>'status'='draft') then raise exception 'Confirmed attendees must be notified before changing the title or unpublishing';end if;
  end if;
  eid:=public.pact_save_public_webinar(eid,p_data->>'title',start_time,end_time,zone,btrim(coalesce(p_data->>'join_url','')),p_data->>'status');
  insert into pact_private.webinar_admin_audit(actor_id,action,webinar_id) values(auth.uid(),case when e.id is null then 'created' else 'updated' end,eid);
  return jsonb_build_object('id',eid);
 elsif p_action='attendance' then
  rid:=(p_data->>'registration_id')::uuid;
  if jsonb_typeof(p_data->'attended') is distinct from 'boolean' or jsonb_typeof(p_data->'expected_attended') is distinct from 'boolean' then raise exception 'Choose an attendance state';end if;
  desired:=(p_data->>'attended')::boolean;
  select * into r from pact_private.webinar_registrations where id=rid for update;
  if r.id is null then raise exception 'Registration not found';end if;
  if r.attended is distinct from (p_data->>'expected_attended')::boolean then raise exception 'Attendance changed. Refresh the attendee list';end if;
  perform public.pact_record_webinar_attendance(rid,desired);
  insert into pact_private.webinar_admin_audit(actor_id,action,webinar_id,registration_id,attended) values(auth.uid(),'attendance',r.webinar_id,r.id,desired);
  return jsonb_build_object('ok',true);
 end if;
 raise exception 'Unknown webinar action';
end $$;
revoke all on function pact_private.manage_webinars(text,jsonb) from public,anon;
grant execute on function pact_private.manage_webinars(text,jsonb) to authenticated;
create function public.pact_manage_webinars(p_action text,p_data jsonb default '{}'::jsonb) returns jsonb
language sql security invoker set search_path='' as $$ select pact_private.manage_webinars(p_action,p_data); $$;
revoke all on function public.pact_manage_webinars(text,jsonb) from public,anon;
grant execute on function public.pact_manage_webinars(text,jsonb) to authenticated;
