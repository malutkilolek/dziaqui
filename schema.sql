-- Struktura bazy dziarqui studio (Supabase). Bez danych.
create table public.docs (
  owner uuid not null default auth.uid() references auth.users(id) on delete cascade,
  collection text not null check (char_length(collection) between 1 and 64),
  id text not null check (char_length(id) between 1 and 200),
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (owner, collection, id)
);

alter table public.docs enable row level security;
alter table public.docs force row level security;

revoke all on table public.docs from anon;
revoke all on table public.docs from public;
grant select, insert, update, delete on table public.docs to authenticated;

create policy "docs_select_own" on public.docs for select to authenticated using (owner = (select auth.uid()));
create policy "docs_insert_own" on public.docs for insert to authenticated with check (owner = (select auth.uid()));
create policy "docs_update_own" on public.docs for update to authenticated using (owner = (select auth.uid())) with check (owner = (select auth.uid()));
create policy "docs_delete_own" on public.docs for delete to authenticated using (owner = (select auth.uid()));

create or replace function public.docs_touch_updated_at()
returns trigger language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger docs_touch_updated_at before update on public.docs
for each row execute function public.docs_touch_updated_at();
