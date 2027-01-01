-- Run against an environment with the learning profile migration applied.
-- Every synthetic user and answer below is rolled back. No real profiles are read.
begin;
do $test$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  result jsonb;
  n integer;
begin
  insert into auth.users(id) values(a),(b);
  perform set_config('request.jwt.claims', jsonb_build_object('sub',a,'role','authenticated')::text,true);
  set local role authenticated;
  result := public.save_learning_profile_responses('buying',0,
    '{"discover.ownership_models":{"question_version":1,"source_lesson":"discover.ownership-models","value":["owner_manager"]}}',
    array['discover.ownership-models'],false);
  if result->>'revision' <> '1' then raise exception 'first revision failed'; end if;
  begin
    perform public.save_learning_profile_responses('buying',0,'{}','{}',false);
    raise exception 'stale insert accepted';
  exception when serialization_failure then null;
  end;
  result := public.save_learning_profile_responses('buying',1,
    '{"discover.ownership_models":{"question_version":1,"source_lesson":"discover.ownership-models","value":["unsure"]}}',
    array['discover.ownership-models'],true);
  if result->>'revision' <> '2' then raise exception 'second revision failed'; end if;
  begin
    perform public.save_learning_profile_responses('buying',1,'{}','{}',false);
    raise exception 'stale update accepted';
  exception when serialization_failure then null;
  end;
  begin
    perform public.save_learning_profile_responses('buying',2,'{"bad":{"value":42}}','{}',false);
    raise exception 'invalid payload accepted';
  exception when raise_exception then
    if sqlerrm <> 'learning_profile_invalid_answer' then raise; end if;
  end;
  result := public.save_learning_profile_responses('buying',2,'{}',array['discover.ownership-models'],false);
  if result->'answers' <> '{}'::jsonb or (result->>'personalisation_enabled')::boolean
      or jsonb_array_length(result->'completed_lessons') <> 1 then
    raise exception 'clear or opt-out failed';
  end if;
  perform set_config('request.jwt.claims', jsonb_build_object('sub',b,'role','authenticated')::text,true);
  select count(*) into n from public.learning_profile_responses where user_id=a;
  if n <> 0 then raise exception 'cross account read'; end if;
  update public.learning_profile_responses set answers='{}' where user_id=a;
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'cross account update'; end if;
  delete from public.learning_profile_responses where user_id=a;
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'cross account delete'; end if;
  begin
    insert into public.learning_profile_responses(user_id,track) values(a,'transfer');
    raise exception 'cross account insert';
  exception when insufficient_privilege then null;
  end;
  result := public.save_learning_profile_responses('buying',0,'{}','{}',false);
  if result->>'user_id' <> b::text then raise exception 'wrong owner'; end if;
  insert into public.learning_profile_responses(user_id,track) values(b,'transfer');
  begin
    update public.learning_profile_responses set user_id=a where user_id=b and track='transfer';
    raise exception 'ownership reassignment accepted';
  exception when insufficient_privilege then null;
  end;
  set local role anon;
  begin
    perform 1 from public.learning_profile_responses;
    raise exception 'anonymous read allowed';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.save_learning_profile_responses('buying',0,'{}','{}',false);
    raise exception 'anonymous save allowed';
  exception when insufficient_privilege then null;
  end;
  reset role;
end $test$;
rollback;
