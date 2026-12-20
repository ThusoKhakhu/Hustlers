-- 001: Identity and marketplace
create table public.profiles (
  id uuid primary key default gen_random_uuid(),
  user_id text not null unique references auth."user"(id) on delete cascade,
  display_name text not null check (length(btrim(display_name)) between 1 and 120),
  bio text check (bio is null or length(bio) <= 2000),
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.profile_contact (
  user_id text primary key references auth."user"(id) on delete cascade,
  personal_email text,
  personal_phone text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (personal_email is not null or personal_phone is not null)
);
create table public.service_categories (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name text not null unique,
  description text,
  active boolean not null default true,
  sort_order integer not null default 0 check (sort_order >= 0),
  created_at timestamptz not null default now()
);
create table public.service_listings (
  id uuid primary key default gen_random_uuid(),
  provider_user_id text not null default auth.uid() references auth."user"(id) on delete restrict,
  category_id uuid not null references public.service_categories(id) on delete restrict,
  title text not null check (length(btrim(title)) between 1 and 160),
  description text not null check (length(btrim(description)) between 1 and 5000),
  starting_price numeric(10,2) check (starting_price is null or starting_price >= 0),
  currency char(3) not null default 'ZAR',
  status text not null default 'draft' check (status in ('draft','published','paused','archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.listing_service_areas (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references public.service_listings(id) on delete cascade,
  area_name text not null check (length(btrim(area_name)) between 1 and 120),
  city text,
  region text,
  postal_code text,
  created_at timestamptz not null default now(),
  unique (listing_id, area_name)
);
create table public.provider_public_contact (
  provider_user_id text primary key references auth."user"(id) on delete cascade,
  public_contact_enabled boolean not null default false,
  business_phone text,
  whatsapp_number text,
  updated_at timestamptz not null default now(),
  check (business_phone is null or length(btrim(business_phone)) between 7 and 32),
  check (whatsapp_number is null or length(btrim(whatsapp_number)) between 7 and 32),
  check (not public_contact_enabled or business_phone is not null or whatsapp_number is not null)
);
create index service_listings_provider_idx on public.service_listings(provider_user_id);
create index service_listings_category_idx on public.service_listings(category_id);
create index service_listings_discovery_idx on public.service_listings(status, category_id);
create index listing_service_areas_listing_idx on public.listing_service_areas(listing_id);

alter table public.profiles enable row level security;
alter table public.profile_contact enable row level security;
alter table public.service_categories enable row level security;
alter table public.service_listings enable row level security;
alter table public.listing_service_areas enable row level security;
alter table public.provider_public_contact enable row level security;

create policy profiles_public_select on public.profiles for select to anon, authenticated using (true);
create policy profiles_owner_insert on public.profiles for insert to authenticated with check (user_id = (select auth.uid()));
create policy profiles_owner_update on public.profiles for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy profile_contact_owner_all on public.profile_contact for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy categories_active_select on public.service_categories for select to anon, authenticated using (active);
create policy listings_public_or_owner_select on public.service_listings for select to anon, authenticated using (status = 'published' or provider_user_id = (select auth.uid()));
create policy listings_owner_insert on public.service_listings for insert to authenticated with check (provider_user_id = (select auth.uid()));
create policy listings_owner_update on public.service_listings for update to authenticated using (provider_user_id = (select auth.uid())) with check (provider_user_id = (select auth.uid()));
create policy areas_public_select on public.listing_service_areas for select to anon, authenticated using (exists (select 1 from public.service_listings l where l.id = listing_id and l.status = 'published'));
create policy areas_owner_all on public.listing_service_areas for all to authenticated using (exists (select 1 from public.service_listings l where l.id = listing_id and l.provider_user_id = (select auth.uid()))) with check (exists (select 1 from public.service_listings l where l.id = listing_id and l.provider_user_id = (select auth.uid())));
create policy public_contact_select on public.provider_public_contact for select to anon, authenticated using (public_contact_enabled);
create policy public_contact_owner_all on public.provider_public_contact for all to authenticated using (provider_user_id = (select auth.uid())) with check (provider_user_id = (select auth.uid()));

grant select on public.profiles, public.service_categories, public.service_listings, public.listing_service_areas, public.provider_public_contact to anon, authenticated;
grant insert, update on public.profiles, public.service_listings, public.listing_service_areas to authenticated;
grant select, insert, update, delete on public.profile_contact to authenticated;
grant insert, update on public.provider_public_contact to authenticated;
