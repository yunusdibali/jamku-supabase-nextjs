
-- JamKu Supabase schema
-- Jalankan di Supabase SQL Editor.

create extension if not exists "pgcrypto";

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  avatar_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.goals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  category text not null default 'General',
  target_minutes integer not null check (target_minutes > 0),
  daily_target_minutes integer not null check (daily_target_minutes > 0),
  start_date date not null,
  description text,
  created_at timestamptz not null default now()
);

create table if not exists public.activity_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  goal_id uuid not null references public.goals(id) on delete cascade,
  date date not null,
  action text not null,
  detail text,
  duration_minutes integer not null check (duration_minutes > 0),
  footage_count integer not null default 0 check (footage_count >= 0),
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.milestones (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  goal_id uuid not null references public.goals(id) on delete cascade,
  percent numeric not null check (percent > 0 and percent <= 100),
  reward text not null,
  unlocked_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  goal_id uuid references public.goals(id) on delete cascade,
  milestone_id uuid references public.milestones(id) on delete set null,
  title text not null,
  reward text,
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.goals enable row level security;
alter table public.activity_logs enable row level security;
alter table public.milestones enable row level security;
alter table public.notifications enable row level security;

drop policy if exists "profiles select own" on public.profiles;
create policy "profiles select own" on public.profiles
for select using ((select auth.uid()) = id);

drop policy if exists "profiles update own" on public.profiles;
create policy "profiles update own" on public.profiles
for update using ((select auth.uid()) = id)
with check ((select auth.uid()) = id);

drop policy if exists "goals all own" on public.goals;
create policy "goals all own" on public.goals
for all using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists "activity logs all own" on public.activity_logs;
create policy "activity logs all own" on public.activity_logs
for all using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists "milestones all own" on public.milestones;
create policy "milestones all own" on public.milestones
for all using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists "notifications all own" on public.notifications;
create policy "notifications all own" on public.notifications
for all using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create index if not exists goals_user_id_idx on public.goals(user_id);
create index if not exists activity_logs_user_goal_date_idx on public.activity_logs(user_id, goal_id, date);
create index if not exists activity_logs_user_action_detail_idx on public.activity_logs(user_id, action, detail);
create index if not exists milestones_user_goal_idx on public.milestones(user_id, goal_id);
