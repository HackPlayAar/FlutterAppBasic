begin;

create table if not exists public.user_addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users(id) on delete cascade,
  label text not null check (char_length(btrim(label)) between 1 and 40),
  address text not null check (char_length(btrim(address)) between 1 and 300),
  created_at timestamptz not null default now()
);

create index if not exists user_addresses_user_created_idx
  on public.user_addresses (user_id, created_at desc);

alter table public.user_addresses enable row level security;

revoke all on public.user_addresses from public, anon, authenticated;
grant select on public.user_addresses to authenticated;
grant insert (label, address) on public.user_addresses to authenticated;

drop policy if exists "Read own addresses" on public.user_addresses;
create policy "Read own addresses"
on public.user_addresses
for select to authenticated
using ((select auth.uid()) = user_id);

drop policy if exists "Add own addresses" on public.user_addresses;
create policy "Add own addresses"
on public.user_addresses
for insert to authenticated
with check ((select auth.uid()) = user_id);

commit;
