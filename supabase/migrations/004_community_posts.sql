-- ============================================================================
-- RideWise Migration 004: Community Posts and Interactions
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Posts Table
-- ----------------------------------------------------------------------------
create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  community_id uuid not null references public.communities(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  content text,
  image_url text,
  upvotes_count integer not null default 0,
  comments_count integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 2. Post Votes Table (to prevent double voting)
-- ----------------------------------------------------------------------------
create table if not exists public.post_votes (
  post_id uuid references public.posts(id) on delete cascade,
  user_id uuid references public.profiles(id) on delete cascade,
  vote_type integer check (vote_type in (-1, 1)), -- 1 for upvote, -1 for downvote
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

-- ----------------------------------------------------------------------------
-- 3. Comments Table
-- ----------------------------------------------------------------------------
create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  content text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 4. RLS & Policies
-- ----------------------------------------------------------------------------
alter table public.posts enable row level security;
alter table public.post_votes enable row level security;
alter table public.comments enable row level security;

-- Posts policies
create policy "Posts are viewable by everyone" on public.posts
  for select using (true);

create policy "Authenticated users can create posts" on public.posts
  for insert to authenticated with check (
    auth.uid() = author_id
    and exists (
      select 1 from public.community_members
      where community_id = posts.community_id and user_id = auth.uid()
    )
  );

-- Votes policies
create policy "Users can vote once per post" on public.post_votes
  for all to authenticated using (auth.uid() = user_id);

-- Comments policies
create policy "Comments are viewable by everyone" on public.comments
  for select using (true);

create policy "Authenticated users can comment" on public.comments
  for insert to authenticated with check (auth.uid() = author_id);

-- ----------------------------------------------------------------------------
-- 5. Helper function for voting
-- ----------------------------------------------------------------------------
create or replace function public.handle_post_vote()
returns trigger as $$
begin
  if (TG_OP = 'INSERT') then
    update public.posts set upvotes_count = upvotes_count + new.vote_type where id = new.post_id;
  elsif (TG_OP = 'UPDATE') then
    update public.posts set upvotes_count = upvotes_count - old.vote_type + new.vote_type where id = new.post_id;
  elsif (TG_OP = 'DELETE') then
    update public.posts set upvotes_count = upvotes_count - old.vote_type where id = old.post_id;
  end if;
  return null;
end;
$$ language plpgsql security definer;

create trigger trg_handle_post_vote
  after insert or update or delete on public.post_votes
  for each row execute function public.handle_post_vote();

-- ----------------------------------------------------------------------------
-- 6. Grants & Realtime
-- ----------------------------------------------------------------------------
grant select, insert, update, delete on public.posts to authenticated;
grant select, insert, update, delete on public.post_votes to authenticated;
grant select, insert, update, delete on public.comments to authenticated;

alter publication supabase_realtime add table public.posts;
alter publication supabase_realtime add table public.comments;
alter publication supabase_realtime add table public.post_votes;
