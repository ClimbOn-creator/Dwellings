-- Private, append-only acknowledgments. The database records the time.
create table public.learning_terms_acknowledgments (
  user_id uuid not null references auth.users(id) on delete cascade,
  version text not null check (length(version) between 1 and 100),
  acknowledged_at timestamptz not null default now(),
  primary key (user_id, version)
);

alter table public.learning_terms_acknowledgments enable row level security;
revoke all on public.learning_terms_acknowledgments from public, anon, authenticated;
grant select on public.learning_terms_acknowledgments to authenticated;
grant insert (user_id, version) on public.learning_terms_acknowledgments to authenticated;

create policy learning_terms_read_own on public.learning_terms_acknowledgments
  for select to authenticated using ((select auth.uid()) = user_id);
create policy learning_terms_acknowledge_own on public.learning_terms_acknowledgments
  for insert to authenticated with check ((select auth.uid()) = user_id);
