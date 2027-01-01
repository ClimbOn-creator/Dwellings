-- Private learning answers, distinct from public site_content and provider bios.
create table public.learning_profile_responses (
  user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  track text not null check (track in ('buying', 'succession', 'transfer')),
  answers jsonb not null default '{}'::jsonb
    check (jsonb_typeof(answers) = 'object' and octet_length(answers::text) <= 65536),
  completed_lessons text[] not null default '{}'
    check (cardinality(completed_lessons) <= 256),
  personalisation_enabled boolean not null default false,
  revision integer not null default 1 check (revision > 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, track)
);
alter table public.learning_profile_responses enable row level security;
revoke all on public.learning_profile_responses from public, anon, authenticated;
grant select, insert, update, delete on public.learning_profile_responses to authenticated;
create policy learning_profile_owner_select on public.learning_profile_responses
  for select to authenticated using ((select auth.uid()) = user_id);
create policy learning_profile_owner_insert on public.learning_profile_responses
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy learning_profile_owner_update on public.learning_profile_responses
  for update to authenticated using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy learning_profile_owner_delete on public.learning_profile_responses
  for delete to authenticated using ((select auth.uid()) = user_id);

create function public.save_learning_profile_responses(
  p_track text, p_expected_revision integer, p_answers jsonb,
  p_completed_lessons text[], p_personalisation_enabled boolean
) returns jsonb language plpgsql security invoker set search_path = '' as $$
declare
  saved public.learning_profile_responses;
  entry record;
  normalized jsonb := '{}'::jsonb;
  old_answers jsonb;
begin
  if auth.uid() is null then raise exception 'learning_profile_sign_in_required'; end if;
  if p_track not in ('buying', 'succession', 'transfer') or p_track is null
    or p_expected_revision is null or p_expected_revision < 0
    or p_answers is null or jsonb_typeof(p_answers) <> 'object'
    or octet_length(p_answers::text) > 65536
    or p_completed_lessons is null or cardinality(p_completed_lessons) > 256
    or p_personalisation_enabled is null then
    raise exception 'learning_profile_invalid_payload';
  end if;
  if exists (select 1 from unnest(p_completed_lessons) v
      where v is null or length(v) > 160 or v !~ '^[a-zA-Z0-9_.-]+$') then
    raise exception 'learning_profile_invalid_completion';
  end if;
  select answers into old_answers from public.learning_profile_responses
    where user_id = auth.uid() and track = p_track;
  for entry in select key, value from jsonb_each(p_answers) loop
    if length(entry.key) > 160 or entry.key !~ '^[a-zA-Z0-9_.-]+$'
      or jsonb_typeof(entry.value) <> 'object'
      or entry.value->>'question_version' is null
      or entry.value->>'question_version' !~ '^[1-9][0-9]{0,3}$'
      or entry.value->>'source_lesson' is null
      or length(entry.value->>'source_lesson') > 160
      or entry.value->>'source_lesson' !~ '^[a-zA-Z0-9_.-]+$'
      or entry.value->'value' is null then
      raise exception 'learning_profile_invalid_answer';
    end if;
    if jsonb_typeof(entry.value->'value') = 'string' then
      if length(entry.value->>'value') > 800 then raise exception 'learning_profile_note_too_long'; end if;
    elsif jsonb_typeof(entry.value->'value') = 'array' then
      if jsonb_array_length(entry.value->'value') > 20
        or exists (select 1 from jsonb_array_elements(entry.value->'value') v
          where jsonb_typeof(v) <> 'string' or length(v #>> '{}') > 100
          or (v #>> '{}') !~ '^[a-zA-Z0-9_.-]+$') then
        raise exception 'learning_profile_invalid_choices';
      end if;
    else raise exception 'learning_profile_invalid_value';
    end if;
    normalized := normalized || jsonb_build_object(entry.key,
      jsonb_build_object('question_version', (entry.value->>'question_version')::integer,
        'source_lesson', entry.value->>'source_lesson', 'value', entry.value->'value',
        'updated_at', case when old_answers->entry.key->'value' = entry.value->'value'
          and old_answers->entry.key->'question_version' = entry.value->'question_version'
          then coalesce(old_answers->entry.key->>'updated_at', now()::text) else now()::text end));
  end loop;
  if p_expected_revision = 0 then
    insert into public.learning_profile_responses(user_id, track, answers,
      completed_lessons, personalisation_enabled)
      values (auth.uid(), p_track, normalized, p_completed_lessons, p_personalisation_enabled)
      on conflict (user_id, track) do nothing returning * into saved;
  else
    update public.learning_profile_responses set answers = normalized,
      completed_lessons = p_completed_lessons,
      personalisation_enabled = p_personalisation_enabled,
      revision = revision + 1, updated_at = now()
      where user_id = auth.uid() and track = p_track and revision = p_expected_revision
      returning * into saved;
  end if;
  if saved.user_id is null then raise exception 'learning_profile_conflict' using errcode = '40001'; end if;
  return to_jsonb(saved);
end;
$$;
revoke all on function public.save_learning_profile_responses(text, integer, jsonb, text[], boolean)
  from public, anon, authenticated;
grant execute on function public.save_learning_profile_responses(text, integer, jsonb, text[], boolean)
  to authenticated;
