insert into storage.buckets(id,name,public,file_size_limit) values('beamng-files','beamng-files',true,104857600) on conflict(id) do update set public=true,file_size_limit=104857600;
create table if not exists public.downloads(id uuid primary key default gen_random_uuid(),original_name text not null,category text not null check(category in('Fahrzeuge','Maps','Mods','Sonstiges')),size bigint not null,storage_path text not null unique,created_at timestamptz not null default now());
alter table public.downloads enable row level security;
create policy "Public can read download list" on public.downloads for select to anon,authenticated using(true);
create policy "Public can add download records" on public.downloads for insert to anon,authenticated with check(category in('Fahrzeuge','Maps','Mods','Sonstiges') and char_length(original_name) between 1 and 180 and size>0 and size<=104857600);
create policy "Public can upload BeamNG files" on storage.objects for insert to anon,authenticated with check(bucket_id='beamng-files');
create policy "Public can list BeamNG files" on storage.objects for select to anon,authenticated using(bucket_id='beamng-files');
-- Keine öffentliche Löschregel: Löschen nur über die geschützte Netlify Function.
