-- Kullanıcı başına görev listesi
create table public.todos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  text text not null check (char_length(btrim(text)) between 1 and 200),
  done boolean not null default false,
  created_at timestamptz not null default now()
);

create index todos_user_id_created_at_idx on public.todos (user_id, created_at);

-- Herkes yalnızca kendi görevlerini görür ve değiştirir
alter table public.todos enable row level security;

create policy "Kendi gorevlerini gorur" on public.todos
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "Kendine gorev ekler" on public.todos
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "Kendi gorevini gunceller" on public.todos
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "Kendi gorevini siler" on public.todos
  for delete to authenticated using ((select auth.uid()) = user_id);

revoke all on public.todos from anon, authenticated;
grant select, insert, delete on public.todos to authenticated;
grant update (done) on public.todos to authenticated;
