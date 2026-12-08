-- Run in Supabase SQL Editor. Set app_metadata.is_admin=true on the admin user.
create extension if not exists pgcrypto;
create table if not exists public.posts (
 id uuid primary key default gen_random_uuid(), title text not null, slug text not null unique,
 excerpt text not null default '', body_html text not null default '', cover_image text,
 published boolean not null default false, published_at timestamptz,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.projects (
 id uuid primary key default gen_random_uuid(), title text not null, category text not null default '',
 summary text not null default '', cover_image text, live_url text, repo_url text,
 published boolean not null default false, sort_order integer not null default 0,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.contact_requests (
 id uuid primary key default gen_random_uuid(), request_type text not null check (request_type in ('contact','project_request')),
 name text not null, email text not null, message text not null default '', service text, budget text, details text,
 created_at timestamptz not null default now()
);
create or replace function public.is_portfolio_admin() returns boolean language sql stable security invoker set search_path = '' as $$
 select coalesce((auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean, false)
$$;
create or replace function public.set_updated_at() returns trigger language plpgsql set search_path = '' as $$
begin new.updated_at = now(); return new; end;
$$;
drop trigger if exists posts_updated_at on public.posts;
create trigger posts_updated_at before update on public.posts for each row execute function public.set_updated_at();
drop trigger if exists projects_updated_at on public.projects;
create trigger projects_updated_at before update on public.projects for each row execute function public.set_updated_at();
alter table public.posts enable row level security;
alter table public.projects enable row level security;
alter table public.contact_requests enable row level security;
drop policy if exists "Published posts are public" on public.posts;
create policy "Published posts are public" on public.posts for select to anon, authenticated using (published or public.is_portfolio_admin());
drop policy if exists "Admins manage posts" on public.posts;
create policy "Admins manage posts" on public.posts for all to authenticated using (public.is_portfolio_admin()) with check (public.is_portfolio_admin());
drop policy if exists "Published projects are public" on public.projects;
create policy "Published projects are public" on public.projects for select to anon, authenticated using (published or public.is_portfolio_admin());
drop policy if exists "Admins manage projects" on public.projects;
create policy "Admins manage projects" on public.projects for all to authenticated using (public.is_portfolio_admin()) with check (public.is_portfolio_admin());
drop policy if exists "Admins read contact requests" on public.contact_requests;
create policy "Admins read contact requests" on public.contact_requests for select to authenticated using (public.is_portfolio_admin());
drop policy if exists "Admins update contact requests" on public.contact_requests;
create policy "Admins update contact requests" on public.contact_requests for update to authenticated using (public.is_portfolio_admin()) with check (public.is_portfolio_admin());
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values ('portfolio-media','portfolio-media',true,8388608,array['image/jpeg','image/png','image/webp','image/gif']) on conflict(id) do update set public=true,file_size_limit=8388608,allowed_mime_types=array['image/jpeg','image/png','image/webp','image/gif'];
drop policy if exists "Public reads portfolio media" on storage.objects;
create policy "Public reads portfolio media" on storage.objects for select to anon,authenticated using (bucket_id='portfolio-media');
drop policy if exists "Admins upload portfolio media" on storage.objects;
create policy "Admins upload portfolio media" on storage.objects for insert to authenticated with check (bucket_id='portfolio-media' and public.is_portfolio_admin());
drop policy if exists "Admins update portfolio media" on storage.objects;
create policy "Admins update portfolio media" on storage.objects for update to authenticated using (bucket_id='portfolio-media' and public.is_portfolio_admin()) with check (bucket_id='portfolio-media' and public.is_portfolio_admin());
drop policy if exists "Admins delete portfolio media" on storage.objects;
create policy "Admins delete portfolio media" on storage.objects for delete to authenticated using (bucket_id='portfolio-media' and public.is_portfolio_admin());
grant select on public.posts,public.projects to anon,authenticated;
grant insert,update,delete on public.posts,public.projects to authenticated;
grant select,update on public.contact_requests to authenticated;
