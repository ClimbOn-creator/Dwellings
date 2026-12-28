-- Run inside BEGIN / ROLLBACK. No fixtures survive.
select set_config('request.jwt.claim.sub',(select user_id::text from public.affinity_admins order by user_id limit 1),true);
select set_config('pact.test.baseline',public.pact_public_webinar_snapshot()::text,true);
set local role authenticated;
do $$
declare result jsonb; eid uuid; failed boolean; data jsonb;
begin
 data:=jsonb_build_object('title','Admin fixture webinar','timezone','UTC','start_local',to_char(now()-interval '2 days','YYYY-MM-DD HH24:MI'),'end_local',to_char(now()-interval '2 days'+interval '1 hour','YYYY-MM-DD HH24:MI'),'status','draft','join_url','https://meeting.example.test/private');
 result:=public.pact_manage_webinars('save',data); eid:=(result->>'id')::uuid;
 perform set_config('pact.test.event',eid::text,true);
 data:=data||jsonb_build_object('id',eid,'revision',1,'status','completed');
 perform public.pact_manage_webinars('save',data);
 failed:=false;
 begin perform public.pact_manage_webinars('save',data);exception when others then failed:=true;end;
 if not failed then raise exception 'Stale event revision was accepted';end if;
 result:=public.pact_manage_webinars('overview');
 if not exists(select 1 from jsonb_array_elements(result->'events') item where item->>'id'=eid::text and item->>'status'='completed') then raise exception 'Saved event missing from overview';end if;
 failed:=false;
 begin perform public.pact_manage_webinars('save',jsonb_build_object('title','Impossible clock time','timezone','America/Toronto','start_local','2027-03-14 02:30','end_local','2027-03-14 04:00','status','draft'));exception when others then failed:=true;end;
 if not failed then raise exception 'Nonexistent daylight saving time was accepted';end if;
 failed:=false;
 begin perform public.pact_manage_webinars('save',data||jsonb_build_object('revision',2,'status','scheduled'));exception when others then failed:=true;end;
 if not failed then raise exception 'Completed event was reopened';end if;
end $$;
reset role;
insert into pact_private.webinar_registrations(webinar_id,email,name,phone,status,token_hash,cancel_hash,cancel_token)
 values(current_setting('pact.test.event')::uuid,'admin-fixture-attendee@example.test','Admin Fixture Attendee','123','confirmed',repeat('7',64),repeat('8',64),repeat('8',64));
select set_config('pact.test.registration',(select id::text from pact_private.webinar_registrations where webinar_id=current_setting('pact.test.event')::uuid),true);
set local role authenticated;
do $$
declare result jsonb; failed boolean; rid uuid:=current_setting('pact.test.registration')::uuid;
begin
 result:=public.pact_manage_webinars('registrations',jsonb_build_object('webinar_id',current_setting('pact.test.event'),'query','Fixture'));
 if(result->>'total')::int<>1 or jsonb_array_length(result->'rows')<>1 then raise exception 'Contact search failed';end if;
 if result::text like '%token%' or result::text like '%cancel_hash%' then raise exception 'Secret registration tokens leaked into admin list';end if;
 perform public.pact_manage_webinars('attendance',jsonb_build_object('registration_id',rid,'attended',true,'expected_attended',false));
 result:=public.pact_public_webinar_snapshot();
 if(result->>'people_helped')::int<>((current_setting('pact.test.baseline')::jsonb)->>'people_helped')::int+1 then raise exception 'Admin attendance did not update public tally';end if;
 failed:=false;
 begin perform public.pact_manage_webinars('attendance',jsonb_build_object('registration_id',rid,'attended',false,'expected_attended',false));exception when others then failed:=true;end;
 if not failed then raise exception 'Stale attendance update was accepted';end if;
 perform public.pact_manage_webinars('attendance',jsonb_build_object('registration_id',rid,'attended',false,'expected_attended',true));
 result:=public.pact_public_webinar_snapshot();
 if(result->>'people_helped')::int<>((current_setting('pact.test.baseline')::jsonb)->>'people_helped')::int then raise exception 'Correcting attendance did not correct tally';end if;
 if has_table_privilege('authenticated','pact_private.webinar_registrations','select') or has_table_privilege('authenticated','pact_private.webinar_admin_audit','select') or has_function_privilege('anon','public.pact_manage_webinars(text,jsonb)','execute') then raise exception 'Admin data exposed directly';end if;
end $$;
reset role;
select set_config('request.jwt.claim.sub',gen_random_uuid()::text,true);
set local role authenticated;
do $$
declare failed boolean:=false;
begin
 begin perform public.pact_manage_webinars('overview');exception when insufficient_privilege then failed:=true;end;
 if not failed then raise exception 'Nonadmin accessed webinar contacts';end if;
end $$;
reset role;
select count(*)>=4 as admin_actions_audited from pact_private.webinar_admin_audit where webinar_id=current_setting('pact.test.event')::uuid;
