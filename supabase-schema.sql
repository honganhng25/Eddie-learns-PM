-- PRODUCT LAB: private cloud backup table
-- Run this entire script in Supabase Dashboard -> SQL Editor.
-- The browser app uses only the publishable/anon key. RLS protects each account's row.

create table if not exists public.product_lab_state (
  user_id uuid primary key references auth.users (id) on delete cascade,
  state jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.product_lab_state enable row level security;

-- No unauthenticated access. Authenticated users can access only their own row.
revoke all on table public.product_lab_state from anon, authenticated;
grant select, insert, update on table public.product_lab_state to authenticated;

drop policy if exists "Users can read their own PRODUCT LAB state" on public.product_lab_state;
create policy "Users can read their own PRODUCT LAB state"
  on public.product_lab_state
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can create their own PRODUCT LAB state" on public.product_lab_state;
create policy "Users can create their own PRODUCT LAB state"
  on public.product_lab_state
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can update their own PRODUCT LAB state" on public.product_lab_state;
create policy "Users can update their own PRODUCT LAB state"
  on public.product_lab_state
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create index if not exists product_lab_state_updated_at_idx
  on public.product_lab_state (updated_at desc);
