-- 003: Communication
create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references public.service_listings(id) on delete restrict,
  customer_user_id text not null default auth.uid() references auth."user"(id) on delete restrict,
  provider_user_id text not null references auth."user"(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (customer_user_id <> provider_user_id),
  unique (listing_id, customer_user_id, provider_user_id)
);
create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete restrict,
  sender_user_id text not null default auth.uid() references auth."user"(id) on delete restrict,
  content text not null check (length(btrim(content)) between 1 and 2000),
  created_at timestamptz not null default now()
);
create index conversations_customer_idx on public.conversations(customer_user_id);
create index conversations_provider_idx on public.conversations(provider_user_id);
create index conversations_listing_idx on public.conversations(listing_id);
create index messages_conversation_time_idx on public.messages(conversation_id, created_at, id);
create index messages_sender_idx on public.messages(sender_user_id);

alter table public.conversations enable row level security;
alter table public.messages enable row level security;
create policy conversations_participant_select on public.conversations for select to authenticated using (customer_user_id = (select auth.uid()) or provider_user_id = (select auth.uid()));
create policy conversations_customer_insert on public.conversations for insert to authenticated with check (customer_user_id = (select auth.uid()) and customer_user_id <> provider_user_id and exists (select 1 from public.service_listings l where l.id = listing_id and l.provider_user_id = provider_user_id));
create policy messages_participant_select on public.messages for select to authenticated using (exists (select 1 from public.conversations c where c.id = conversation_id and (c.customer_user_id = (select auth.uid()) or c.provider_user_id = (select auth.uid()))));
create policy messages_participant_insert on public.messages for insert to authenticated with check (sender_user_id = (select auth.uid()) and exists (select 1 from public.conversations c where c.id = conversation_id and (c.customer_user_id = (select auth.uid()) or c.provider_user_id = (select auth.uid()))));

grant select, insert on public.conversations to authenticated;
grant select, insert on public.messages to authenticated;
