-- Daniela can publish on the main site. Keep Learning content read-only for
-- her, including when content is saved through an older editor RPC.
create or replace function public.protect_learning_copy_from_site_editor()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
declare
  content_slot text;
begin
  content_slot := case when tg_op = 'DELETE' then old.content_key else new.content_key end;

  if (
    content_slot = 'dashboard.header.learning'
    or content_slot ~ '^(learning[.]|transaction[.]|(copy|image|section)[.](learning[._-]|transaction_learning[._-]|deal_comparison_page[._-]))'
  ) and exists (
    select 1
    from auth.users account
    where account.id = auth.uid()
      and lower(account.email) = 'dfisch5@gmail.com'
  ) then
    raise exception 'Learning dashboard content is read-only for this editor'
      using errcode = '42501';
  end if;

  if tg_op = 'DELETE' then
    return old;
  end if;
  return new;
end;
$$;

revoke all on function public.protect_learning_copy_from_site_editor()
  from public, anon, authenticated;

create trigger protect_learning_copy_from_site_editor
  before insert or update or delete on public.site_content
  for each row execute function public.protect_learning_copy_from_site_editor();
