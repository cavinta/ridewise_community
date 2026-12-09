-- ============================================================================
-- RideWise Migration 003: Communities and Messages Implementation
-- Supports dynamic discovery, community metadata, and real-time messaging.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Communities Table
-- ----------------------------------------------------------------------------
create table if not exists public.communities (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  slug text not null unique,
  description text,
  topics text[] default '{}',
  type text not null default 'public' check (type in ('public', 'restricted', 'private')),
  is_mature boolean not null default false,
  creator_id uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 2. Community Members Table
-- ----------------------------------------------------------------------------
create table if not exists public.community_members (
  community_id uuid references public.communities(id) on delete cascade,
  user_id uuid references public.profiles(id) on delete cascade,
  role text not null default 'member' check (role in ('member', 'moderator', 'admin')),
  created_at timestamptz not null default now(),
  primary key (community_id, user_id)
);

-- ----------------------------------------------------------------------------
-- 3. Messages Table
-- ----------------------------------------------------------------------------
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references public.profiles(id) on delete cascade,
  recipient_id uuid not null, -- Can be a Profile ID or Community ID
  content text not null,
  type text not null default 'text',
  is_community_message boolean not null default false,
  created_at timestamptz not null default now()
);

-- Indexes for efficient querying
create index if not exists messages_sender_id_idx on public.messages (sender_id);
create index if not exists messages_recipient_id_idx on public.messages (recipient_id);
create index if not exists communities_slug_idx on public.communities (slug);

-- ----------------------------------------------------------------------------
-- 4. Triggers for updated_at
-- ----------------------------------------------------------------------------
create trigger trg_communities_updated_at
  before update on public.communities
  for each row
  execute function public.set_updated_at();

-- ----------------------------------------------------------------------------
-- 5. Row Level Security (RLS)
-- ----------------------------------------------------------------------------
alter table public.communities enable row level security;
alter table public.community_members enable row level security;
alter table public.messages enable row level security;

-- Communities policies
drop policy if exists "Communities are viewable by members or if public" on public.communities;
create policy "Communities are viewable by members or if public"
  on public.communities for select
  using (
    type = 'public'
    or exists (
      select 1 from public.community_members
      where community_id = id and user_id = auth.uid()
    )
  );

drop policy if exists "Authenticated users can create communities" on public.communities;
create policy "Authenticated users can create communities"
  on public.communities for insert
  to authenticated
  with check (auth.uid() = creator_id);

drop policy if exists "Creators and admins can update communities" on public.communities;
create policy "Creators and admins can update communities"
  on public.communities for update
  to authenticated
  using (
    auth.uid() = creator_id
    or exists (
      select 1 from public.community_members
      where community_id = id and user_id = auth.uid() and role in ('admin', 'moderator')
    )
  );

-- Community Members policies
drop policy if exists "Members can view membership" on public.community_members;
create policy "Members can view membership"
  on public.community_members for select
  to authenticated
  using (true); -- Allow all authenticated users to see who is where for now

drop policy if exists "Users can join public communities" on public.community_members;
create policy "Users can join public communities"
  on public.community_members for insert
  to authenticated
  with check (
    auth.uid() = user_id
    and exists (
      select 1 from public.communities
      where id = community_id and type = 'public'
    )
  );

-- Messages policies
drop policy if exists "Users can view their messages" on public.messages;
create policy "Users can view their messages"
  on public.messages for select
  to authenticated
  using (
    auth.uid() = sender_id
    or auth.uid() = recipient_id
    or (is_community_message and exists (
      select 1 from public.community_members
      where community_id = recipient_id and user_id = auth.uid()
    ))
  );

drop policy if exists "Users can send messages" on public.messages;
create policy "Users can send messages"
  on public.messages for insert
  to authenticated
  with check (
    auth.uid() = sender_id
    and (
      not is_community_message
      or exists (
        select 1 from public.community_members
        where community_id = recipient_id and user_id = auth.uid()
      )
    )
  );

-- ----------------------------------------------------------------------------
-- 6. Grants
-- ----------------------------------------------------------------------------
grant select, insert, update on public.communities to authenticated;
grant select, insert, delete on public.community_members to authenticated;
grant select, insert on public.messages to authenticated;

-- Enable Realtime for these tables
alter publication supabase_realtime add table public.messages;
alter publication supabase_realtime add table public.communities;
alter publication supabase_realtime add table public.community_members;
