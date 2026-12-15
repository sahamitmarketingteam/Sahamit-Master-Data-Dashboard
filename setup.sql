-- วางทั้งไฟล์นี้ใน Supabase > SQL Editor แล้วกด Run (ครั้งเดียว)
create table if not exists public.kv (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz default now()
);
alter table public.kv enable row level security;
drop policy if exists "kv_read" on public.kv;
drop policy if exists "kv_write" on public.kv;
create policy "kv_read" on public.kv for select using (true);
create policy "kv_write" on public.kv for all to authenticated using (true) with check (true);

insert into storage.buckets (id, name, public, file_size_limit)
values ('media', 'media', true, 52428800)
on conflict (id) do update set public = true, file_size_limit = 52428800;

drop policy if exists "media_read" on storage.objects;
drop policy if exists "media_ins" on storage.objects;
drop policy if exists "media_upd" on storage.objects;
drop policy if exists "media_del" on storage.objects;
create policy "media_read" on storage.objects for select using (bucket_id = 'media');
create policy "media_ins" on storage.objects for insert to authenticated with check (bucket_id = 'media');
create policy "media_upd" on storage.objects for update to authenticated using (bucket_id = 'media');
create policy "media_del" on storage.objects for delete to authenticated using (bucket_id = 'media');
