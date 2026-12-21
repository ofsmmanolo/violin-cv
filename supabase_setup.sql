-- Violín CV: backend privado de uso individual en Supabase.
-- Ejecutar en SQL Editor del proyecto. No usar service_role en el navegador.

create table if not exists public.violin_department_data (
  id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.violin_department_data enable row level security;

drop policy if exists "violin_select_own" on public.violin_department_data;
create policy "violin_select_own" on public.violin_department_data
for select to authenticated using (auth.uid() = id);

drop policy if exists "violin_insert_own" on public.violin_department_data;
create policy "violin_insert_own" on public.violin_department_data
for insert to authenticated with check (auth.uid() = id);

drop policy if exists "violin_update_own" on public.violin_department_data;
create policy "violin_update_own" on public.violin_department_data
for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);

grant select, insert, update on public.violin_department_data to authenticated;

insert into storage.buckets (id, name, public, file_size_limit)
values ('violin-files', 'violin-files', false, 52428800)
on conflict (id) do update set public = false, file_size_limit = 52428800;

drop policy if exists "violin_files_select_own" on storage.objects;
create policy "violin_files_select_own" on storage.objects
for select to authenticated
using (bucket_id = 'violin-files' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "violin_files_insert_own" on storage.objects;
create policy "violin_files_insert_own" on storage.objects
for insert to authenticated
with check (bucket_id = 'violin-files' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "violin_files_update_own" on storage.objects;
create policy "violin_files_update_own" on storage.objects
for update to authenticated
using (bucket_id = 'violin-files' and (storage.foldername(name))[1] = auth.uid()::text)
with check (bucket_id = 'violin-files' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "violin_files_delete_own" on storage.objects;
create policy "violin_files_delete_own" on storage.objects
for delete to authenticated
using (bucket_id = 'violin-files' and (storage.foldername(name))[1] = auth.uid()::text);
