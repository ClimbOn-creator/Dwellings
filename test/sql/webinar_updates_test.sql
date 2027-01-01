set local role service_role;
do $$
declare target_email text:=gen_random_uuid()::text||'@webinar.test'; lead_id uuid; r jsonb; i integer;
 token text:=replace(gen_random_uuid()::text||gen_random_uuid()::text,'-','');
 optout text:=replace(gen_random_uuid()::text||gen_random_uuid()::text,'-','');
 ip text:=replace(gen_random_uuid()::text||gen_random_uuid()::text,'-','');
 ek text:=replace(gen_random_uuid()::text||gen_random_uuid()::text,'-','');
begin
 r:=public.pact_request_webinar_updates(target_email,'Alex','555',token,optout,optout,ip,ek);lead_id:=(r->>'id')::uuid;
 if not (r->>'send')::boolean or lead_id is null then raise exception 'Initial signup did not request mail';end if;
 if (select status from pact_private.webinar_updates w where w.id=lead_id) <> 'pending' then raise exception 'Signup must start pending';end if;
 r:=public.pact_confirm_webinar_updates(token);
 if not (r->>'ok')::boolean or not (r->>'new')::boolean then raise exception 'Confirmation failed';end if;
 r:=public.pact_confirm_webinar_updates(token);
 if (r->>'new')::boolean then raise exception 'Confirmation not idempotent';end if;
 r:=public.pact_request_webinar_updates(target_email,'Changed','',repeat('e',64),repeat('f',64),repeat('f',64),ip,ek);
 if (r->>'send')::boolean then raise exception 'Duplicate confirmation mail sent';end if;
 if (select name from pact_private.webinar_updates w where w.id=lead_id) <> 'Alex' then raise exception 'Duplicate request replaced confirmed contact';end if;
 perform public.pact_unsubscribe_webinar_updates(optout);
 r:=public.pact_confirm_webinar_updates(token);
 if (r->>'ok')::boolean then raise exception 'Old token revived an unsubscribed signup';end if;
 for i in 1..4 loop
  r:=public.pact_request_webinar_updates(target_email,'Alex','',repeat('e',64),repeat('f',64),repeat('f',64),ip,ek);
 end loop;
 if not (r->>'limited')::boolean then raise exception 'Rate limiting failed';end if;
 token:=replace(gen_random_uuid()::text||gen_random_uuid()::text,'-','');
 optout:=replace(gen_random_uuid()::text||gen_random_uuid()::text,'-','');
 ip:=replace(gen_random_uuid()::text||gen_random_uuid()::text,'-','');
 ek:=replace(gen_random_uuid()::text||gen_random_uuid()::text,'-','');
 r:=public.pact_request_webinar_updates(gen_random_uuid()::text||'@webinar.test','Alex','',token,optout,optout,ip,ek);lead_id:=(r->>'id')::uuid;
 update pact_private.webinar_updates set token_expires_at=now()-interval '1 minute' where id=lead_id;
 r:=public.pact_confirm_webinar_updates(token);
 if (r->>'ok')::boolean then raise exception 'Expired token accepted';end if;
 if has_table_privilege('authenticated','pact_private.webinar_updates','select') or has_function_privilege('anon','public.pact_confirm_webinar_updates(text)','execute') then raise exception 'Private subscriber access exposed';end if;
end $$;
reset role;
