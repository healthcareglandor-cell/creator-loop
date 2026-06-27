-- Optional Supabase reference schema.
-- CreatorLoop's selected MVP backend is Convex. This SQL/RLS file is included
-- because the product brief also requested a full SQL schema with policies.
-- Credits below are explicitly internal exposure credits, not YouTube metrics.

create extension if not exists "pgcrypto";

create type public.video_status as enum ('active', 'paused', 'rejected');
create type public.report_status as enum ('open', 'reviewed', 'dismissed');
create type public.credit_kind as enum ('earned', 'spent', 'adjusted');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  creator_niche text not null,
  language text not null,
  youtube_channel_link text not null,
  credits_balance integer not null default 0 check (credits_balance >= 0),
  trust_score integer not null default 80 check (trust_score between 0 and 100),
  is_admin boolean not null default false,
  suspicious boolean not null default false,
  daily_watch_reward_count integer not null default 0,
  daily_submit_count integer not null default 0,
  daily_limit_date date not null default current_date,
  avatar_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.videos (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  video_url text not null,
  video_id text not null check (video_id ~ '^[A-Za-z0-9_-]{11}$'),
  title text not null,
  niche text not null,
  language text not null,
  description text not null default '',
  status public.video_status not null default 'active',
  required_feedback boolean not null default true,
  declared_duration_seconds integer not null check (declared_duration_seconds > 0),
  in_app_engagements integer not null default 0,
  reports_count integer not null default 0,
  boost_credits integer not null default 0,
  paused_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (owner_id, video_id)
);

create table public.watch_history (
  id uuid primary key default gen_random_uuid(),
  video_id uuid not null references public.videos(id) on delete cascade,
  viewer_id uuid not null references public.profiles(id) on delete cascade,
  owner_id uuid not null references public.profiles(id) on delete cascade,
  watched_seconds integer not null check (watched_seconds >= 0),
  required_seconds integer not null check (required_seconds > 0),
  page_visible boolean not null,
  card_focused boolean not null,
  rewarded boolean not null default false,
  suspicious boolean not null default false,
  day_key date not null default current_date,
  created_at timestamptz not null default now(),
  unique (video_id, viewer_id)
);

create table public.feedback (
  id uuid primary key default gen_random_uuid(),
  video_id uuid not null references public.videos(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  owner_id uuid not null references public.profiles(id) on delete cascade,
  hook_rating integer not null check (hook_rating between 1 and 5),
  title_rating integer not null check (title_rating between 1 and 5),
  would_continue boolean not null,
  feedback_text text not null,
  meaningful boolean not null default false,
  rewarded boolean not null default false,
  report_spam boolean not null default false,
  created_at timestamptz not null default now(),
  unique (video_id, author_id)
);

create table public.credit_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  amount integer not null,
  kind public.credit_kind not null,
  reason text not null,
  related_video_id uuid references public.videos(id) on delete set null,
  created_at timestamptz not null default now()
);

create table public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  video_id uuid not null references public.videos(id) on delete cascade,
  owner_id uuid not null references public.profiles(id) on delete cascade,
  reason text not null,
  status public.report_status not null default 'open',
  created_at timestamptz not null default now(),
  unique (reporter_id, video_id)
);

create table public.boosts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  video_id uuid not null references public.videos(id) on delete cascade,
  credits_spent integer not null check (credits_spent > 0),
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create index videos_feed_idx on public.videos (status, niche, language, boost_credits desc);
create index watch_history_viewer_day_idx on public.watch_history (viewer_id, day_key);
create index reports_status_idx on public.reports (status);
create index profiles_suspicious_idx on public.profiles (suspicious);

alter table public.profiles enable row level security;
alter table public.videos enable row level security;
alter table public.watch_history enable row level security;
alter table public.feedback enable row level security;
alter table public.credit_transactions enable row level security;
alter table public.reports enable row level security;
alter table public.boosts enable row level security;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce((select is_admin from public.profiles where id = auth.uid()), false);
$$;

create policy "profiles read own or admin"
on public.profiles for select
using (id = auth.uid() or public.is_admin());

create policy "profiles insert own"
on public.profiles for insert
with check (id = auth.uid());

create policy "profiles update own basic fields"
on public.profiles for update
using (id = auth.uid() or public.is_admin())
with check (id = auth.uid() or public.is_admin());

create policy "active videos visible except own"
on public.videos for select
using (status = 'active' or owner_id = auth.uid() or public.is_admin());

create policy "owners submit videos"
on public.videos for insert
with check (owner_id = auth.uid());

create policy "owners update own non-admin videos"
on public.videos for update
using (owner_id = auth.uid() or public.is_admin())
with check (owner_id = auth.uid() or public.is_admin());

create policy "watch history own rows"
on public.watch_history for select
using (viewer_id = auth.uid() or owner_id = auth.uid() or public.is_admin());

create policy "watch history insert own viewer"
on public.watch_history for insert
with check (
  viewer_id = auth.uid()
  and owner_id <> auth.uid()
  and page_visible
  and card_focused
);

create policy "feedback readable by participants"
on public.feedback for select
using (author_id = auth.uid() or owner_id = auth.uid() or public.is_admin());

create policy "feedback insert by author"
on public.feedback for insert
with check (author_id = auth.uid() and owner_id <> auth.uid());

create policy "credit transactions own or admin"
on public.credit_transactions for select
using (user_id = auth.uid() or public.is_admin());

create policy "reports readable by reporter owner admin"
on public.reports for select
using (reporter_id = auth.uid() or owner_id = auth.uid() or public.is_admin());

create policy "reports insert own"
on public.reports for insert
with check (reporter_id = auth.uid() and owner_id <> auth.uid());

create policy "boosts own or admin"
on public.boosts for select
using (user_id = auth.uid() or public.is_admin());

create policy "boosts insert own"
on public.boosts for insert
with check (user_id = auth.uid());

-- Daily reward limits, credit balance mutation, and engagement increments should
-- be enforced through trusted RPCs or edge functions, not direct client updates.
