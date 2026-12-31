-- Plánovač 2027 — schéma databáze (Supabase projekt ChapterLog). Už je nasazené; soubor je tu jako záloha.
create table if not exists public.planner (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  data       jsonb       not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  constraint planner_data_size check (pg_column_size(data) < 2 * 1024 * 1024)
);
alter table public.planner enable row level security;
drop policy if exists "vlastni radek - cteni" on public.planner;
create policy "vlastni radek - cteni" on public.planner for select using ((select auth.uid()) = user_id);
drop policy if exists "vlastni radek - vlozeni" on public.planner;
create policy "vlastni radek - vlozeni" on public.planner for insert with check ((select auth.uid()) = user_id);
drop policy if exists "vlastni radek - zmena" on public.planner;
create policy "vlastni radek - zmena" on public.planner for update using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
drop policy if exists "vlastni radek - smazani" on public.planner;
create policy "vlastni radek - smazani" on public.planner for delete using ((select auth.uid()) = user_id);
drop trigger if exists planner_touch on public.planner;
create trigger planner_touch before insert or update on public.planner
  for each row execute function public.touch_updated_at();

create or replace function public.planner_books()
returns jsonb language sql stable security invoker set search_path = '' as $$
  select jsonb_build_object(
    'goals', l.data->'settings'->'goals',
    'books', coalesce((
      select jsonb_agg(jsonb_build_object('t', b->>'title','a', b->>'author','s', b->>'status','src', b->>'source','p', b->>'page','ps', b->>'pages','f', b->>'finish','r', b->>'rating'))
      from jsonb_array_elements(l.data->'books') b
      where b->>'status' = 'Čtu' or (b->>'status' = 'Přečteno' and coalesce(b->>'finish','') <> '')), '[]'::jsonb))
  from public.libraries l where l.user_id = (select auth.uid());
$$;
revoke all on function public.planner_books() from public, anon;
grant execute on function public.planner_books() to authenticated;

-- Fotky pro zeď zážitků: soukromý bucket, každý jen do své složky <user_id>/...
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('planner', 'planner', false, 1048576, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;
drop policy if exists "planner fotky - cteni" on storage.objects;
create policy "planner fotky - cteni" on storage.objects for select to authenticated
  using (bucket_id = 'planner' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists "planner fotky - vlozeni" on storage.objects;
create policy "planner fotky - vlozeni" on storage.objects for insert to authenticated
  with check (bucket_id = 'planner' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists "planner fotky - smazani" on storage.objects;
create policy "planner fotky - smazani" on storage.objects for delete to authenticated
  using (bucket_id = 'planner' and (storage.foldername(name))[1] = (select auth.uid())::text);
