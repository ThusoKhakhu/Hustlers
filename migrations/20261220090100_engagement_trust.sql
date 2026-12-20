-- 002: Service engagements and trust
create table public.service_jobs (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references public.service_listings(id) on delete restrict,
  customer_user_id text not null default auth.uid() references auth."user"(id) on delete restrict,
  provider_user_id text not null references auth."user"(id) on delete restrict,
  status text not null default 'requested' check (status in ('requested','accepted','in_progress','completed','cancelled')),
  requested_at timestamptz not null default now(),
  accepted_at timestamptz,
  started_at timestamptz,
  provider_completion_reported_at timestamptz,
  customer_completion_confirmed_at timestamptz,
  completed_at timestamptz,
  cancelled_at timestamptz,
  check (customer_user_id <> provider_user_id),
  check ((status <> 'completed') or (customer_completion_confirmed_at is not null and completed_at is not null))
);
create table public.customer_reviews (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null unique references public.service_jobs(id) on delete restrict,
  customer_user_id text not null default auth.uid() references auth."user"(id) on delete restrict,
  provider_user_id text not null references auth."user"(id) on delete restrict,
  rating smallint not null check (rating between 1 and 5),
  body text check (body is null or length(body) <= 3000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.community_vouches (
  id uuid primary key default gen_random_uuid(),
  provider_user_id text not null references auth."user"(id) on delete cascade,
  voucher_user_id text not null default auth.uid() references auth."user"(id) on delete cascade,
  relationship text check (relationship is null or length(relationship) <= 120),
  message text check (message is null or length(message) <= 1000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (provider_user_id <> voucher_user_id),
  unique (provider_user_id, voucher_user_id)
);
create index service_jobs_listing_idx on public.service_jobs(listing_id);
create index service_jobs_customer_idx on public.service_jobs(customer_user_id);
create index service_jobs_provider_idx on public.service_jobs(provider_user_id);
create index customer_reviews_customer_idx on public.customer_reviews(customer_user_id);
create index customer_reviews_provider_idx on public.customer_reviews(provider_user_id);
create index community_vouches_provider_idx on public.community_vouches(provider_user_id);

alter table public.service_jobs enable row level security;
alter table public.customer_reviews enable row level security;
alter table public.community_vouches enable row level security;

create policy jobs_participant_select on public.service_jobs for select to authenticated using (customer_user_id = (select auth.uid()) or provider_user_id = (select auth.uid()));
create policy jobs_customer_insert on public.service_jobs for insert to authenticated with check (customer_user_id = (select auth.uid()) and customer_user_id <> provider_user_id and exists (select 1 from public.service_listings l where l.id = listing_id and l.provider_user_id = provider_user_id and l.status = 'published'));
create policy reviews_public_select on public.customer_reviews for select to anon, authenticated using (exists (select 1 from public.service_jobs j where j.id = job_id and j.status = 'completed' and j.customer_completion_confirmed_at is not null));
create policy reviews_customer_insert on public.customer_reviews for insert to authenticated with check (customer_user_id = (select auth.uid()) and exists (select 1 from public.service_jobs j where j.id = job_id and j.customer_user_id = (select auth.uid()) and j.provider_user_id = provider_user_id and j.status = 'completed' and j.customer_completion_confirmed_at is not null));
create policy reviews_customer_update on public.customer_reviews for update to authenticated using (customer_user_id = (select auth.uid())) with check (customer_user_id = (select auth.uid()) and exists (select 1 from public.service_jobs j where j.id = job_id and j.customer_user_id = (select auth.uid()) and j.provider_user_id = provider_user_id and j.status = 'completed' and j.customer_completion_confirmed_at is not null));
create policy vouches_public_select on public.community_vouches for select to anon, authenticated using (true);
create policy vouches_owner_insert on public.community_vouches for insert to authenticated with check (voucher_user_id = (select auth.uid()) and provider_user_id <> (select auth.uid()));
create policy vouches_owner_update on public.community_vouches for update to authenticated using (voucher_user_id = (select auth.uid())) with check (voucher_user_id = (select auth.uid()) and provider_user_id <> (select auth.uid()));
create policy vouches_owner_delete on public.community_vouches for delete to authenticated using (voucher_user_id = (select auth.uid()));

grant select, insert on public.service_jobs to authenticated;
grant select on public.customer_reviews to anon, authenticated;
grant insert, update on public.customer_reviews to authenticated;
grant select on public.community_vouches to anon, authenticated;
grant insert, update, delete on public.community_vouches to authenticated;

create schema private;
create function private.accept_service_job(p_job_id uuid) returns void
language plpgsql security definer set search_path = ''
as $$
begin
  update public.service_jobs set status = 'accepted', accepted_at = pg_catalog.now()
   where id = p_job_id and provider_user_id = (select auth.uid()) and status = 'requested';
  if not found then raise exception 'Job is not eligible for provider acceptance'; end if;
end;
$$;
create function private.start_service_job(p_job_id uuid) returns void
language plpgsql security definer set search_path = ''
as $$
begin
  update public.service_jobs set status = 'in_progress', started_at = pg_catalog.now()
   where id = p_job_id and provider_user_id = (select auth.uid()) and status = 'accepted';
  if not found then raise exception 'Job is not eligible to start'; end if;
end;
$$;
create function private.report_service_job_completion(p_job_id uuid) returns void
language plpgsql security definer set search_path = ''
as $$
begin
  update public.service_jobs set provider_completion_reported_at = pg_catalog.now()
   where id = p_job_id and provider_user_id = (select auth.uid()) and status = 'in_progress'
     and customer_completion_confirmed_at is null;
  if not found then raise exception 'Job is not eligible for completion report'; end if;
end;
$$;
create function private.cancel_service_job(p_job_id uuid) returns void
language plpgsql security definer set search_path = ''
as $$
begin
  update public.service_jobs set status = 'cancelled', cancelled_at = pg_catalog.now()
   where id = p_job_id and customer_user_id = (select auth.uid()) and status in ('requested','accepted');
  if not found then raise exception 'Job is not eligible for customer cancellation'; end if;
end;
$$;
create function private.confirm_service_job_completion(p_job_id uuid) returns void
language plpgsql security definer set search_path = ''
as $$
begin
  update public.service_jobs
     set status = 'completed',
         customer_completion_confirmed_at = pg_catalog.now(),
         completed_at = pg_catalog.now()
   where id = p_job_id
     and customer_user_id = (select auth.uid())
     and status = 'in_progress'
     and provider_completion_reported_at is not null;
  if not found then
    raise exception 'Job is not eligible for customer completion confirmation';
  end if;
end;
$$;
revoke all on function private.accept_service_job(uuid), private.start_service_job(uuid), private.report_service_job_completion(uuid), private.cancel_service_job(uuid), private.confirm_service_job_completion(uuid) from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.accept_service_job(uuid), private.start_service_job(uuid), private.report_service_job_completion(uuid), private.cancel_service_job(uuid), private.confirm_service_job_completion(uuid) to authenticated;
