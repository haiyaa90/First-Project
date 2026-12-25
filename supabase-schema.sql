create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default '' check (char_length(display_name) <= 60),
  bio text not null default '' check (char_length(bio) <= 500),
  avatar_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.articles (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.profiles (id) on delete cascade,
  title text not null check (char_length(title) between 1 and 160),
  body text not null check (char_length(body) between 1 and 30000),
  image_path text,
  image_alt text check (char_length(image_alt) <= 300),
  created_at timestamptz not null default now()
);

create index if not exists articles_created_at_idx on public.articles (created_at desc);
create index if not exists articles_author_id_idx on public.articles (author_id);

alter table public.profiles enable row level security;
alter table public.articles enable row level security;

drop policy if exists "Profiles are public" on public.profiles;
create policy "Profiles are public"
  on public.profiles for select
  using (true);

drop policy if exists "Writers can update their profile" on public.profiles;
create policy "Writers can update their profile"
  on public.profiles for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

drop policy if exists "Articles are public" on public.articles;
create policy "Articles are public"
  on public.articles for select
  using (true);

drop policy if exists "Writers can publish articles" on public.articles;
create policy "Writers can publish articles"
  on public.articles for insert
  to authenticated
  with check ((select auth.uid()) = author_id);

drop policy if exists "Writers can edit their articles" on public.articles;
create policy "Writers can edit their articles"
  on public.articles for update
  to authenticated
  using ((select auth.uid()) = author_id)
  with check ((select auth.uid()) = author_id);

drop policy if exists "Writers can delete their articles" on public.articles;
create policy "Writers can delete their articles"
  on public.articles for delete
  to authenticated
  using ((select auth.uid()) = author_id);

create or replace function public.create_profile_for_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id)
  values (new.id)
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists create_profile_after_signup on auth.users;
create trigger create_profile_after_signup
  after insert on auth.users
  for each row execute procedure public.create_profile_for_new_user();

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'article-images',
  'article-images',
  true,
  8388608,
  array['image/jpeg', 'image/png', 'image/webp', 'image/gif']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Article images are public" on storage.objects;
create policy "Article images are public"
  on storage.objects for select
  using (bucket_id = 'article-images');

drop policy if exists "Writers can upload their images" on storage.objects;
create policy "Writers can upload their images"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'article-images'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "Writers can update their images" on storage.objects;
create policy "Writers can update their images"
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'article-images'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'article-images'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "Writers can delete their images" on storage.objects;
create policy "Writers can delete their images"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'article-images'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
