-- ThinkHub Database Schema for Supabase
-- Run this in Supabase SQL Editor

-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- Users Table
create table if not exists public.users (
  id uuid references auth.users on delete cascade primary key,
  name text not null,
  email text unique not null,
  photo_url text,
  university text,
  courses text[] default '{}',
  interests text[] default '{}',
  collaboration_preferences text[] default '{}',
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Groups Table
create table if not exists public.groups (
  id uuid default uuid_generate_v4() primary key,
  name text not null,
  description text,
  type text not null, -- 'study', 'project', 'hobby'
  university text,
  course text,
  member_count integer default 0,
  max_members integer default 10,
  created_by uuid references public.users(id) on delete cascade not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Group Members Table
create table if not exists public.group_members (
  id uuid default uuid_generate_v4() primary key,
  group_id uuid references public.groups(id) on delete cascade not null,
  user_id uuid references public.users(id) on delete cascade not null,
  role text default 'member', -- 'admin', 'member'
  joined_at timestamp with time zone default timezone('utc'::text, now()) not null,
  unique(group_id, user_id)
);

-- Tasks Table
create table if not exists public.tasks (
  id uuid default uuid_generate_v4() primary key,
  group_id uuid references public.groups(id) on delete cascade not null,
  title text not null,
  description text,
  assigned_to uuid references public.users(id) on delete set null,
  status text default 'pending', -- 'pending', 'in_progress', 'completed'
  priority text default 'medium', -- 'low', 'medium', 'high'
  due_date timestamp with time zone,
  created_by uuid references public.users(id) on delete cascade not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Meetups Table
create table if not exists public.meetups (
  id uuid default uuid_generate_v4() primary key,
  group_id uuid references public.groups(id) on delete cascade not null,
  title text not null,
  description text,
  location text not null,
  latitude double precision,
  longitude double precision,
  date timestamp with time zone not null,
  duration_minutes integer default 60,
  max_participants integer,
  created_by uuid references public.users(id) on delete cascade not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Meetup Participants Table
create table if not exists public.meetup_participants (
  id uuid default uuid_generate_v4() primary key,
  meetup_id uuid references public.meetups(id) on delete cascade not null,
  user_id uuid references public.users(id) on delete cascade not null,
  status text default 'going', -- 'going', 'maybe', 'not_going'
  joined_at timestamp with time zone default timezone('utc'::text, now()) not null,
  unique(meetup_id, user_id)
);

-- Row Level Security Policies

-- Users: Can read own profile, all authenticated users can read basic info
alter table public.users enable row level security;

create policy "Users can view own profile" on public.users
  for select using (auth.uid() = id);

create policy "Users can update own profile" on public.users
  for update using (auth.uid() = id);

create policy "Users can insert own profile" on public.users
  for insert with check (auth.uid() = id);

-- Groups: Authenticated users can read, creators can update/delete
alter table public.groups enable row level security;

create policy "Anyone can view groups" on public.groups
  for select using (auth.role() = 'authenticated');

create policy "Authenticated users can create groups" on public.groups
  for insert with check (auth.uid() = created_by);

create policy "Group creators can update their groups" on public.groups
  for update using (auth.uid() = created_by);

create policy "Group creators can delete their groups" on public.groups
  for delete using (auth.uid() = created_by);

-- Group Members: Members can view, admins can manage
alter table public.group_members enable row level security;

create policy "Members can view group membership" on public.group_members
  for select using (auth.role() = 'authenticated');

create policy "Users can join groups" on public.group_members
  for insert with check (auth.uid() = user_id);

create policy "Users can leave groups" on public.group_members
  for delete using (auth.uid() = user_id);

-- Tasks: Group members can view, assigned users can update
alter table public.tasks enable row level security;

create policy "Group members can view tasks" on public.tasks
  for select using (
    exists (
      select 1 from public.group_members
      where group_members.group_id = tasks.group_id
      and group_members.user_id = auth.uid()
    )
  );

create policy "Group members can create tasks" on public.tasks
  for insert with check (
    exists (
      select 1 from public.group_members
      where group_members.group_id = group_id
      and group_members.user_id = auth.uid()
    ) and auth.uid() = created_by
  );

create policy "Task creators and assigned users can update tasks" on public.tasks
  for update using (
    auth.uid() = created_by or auth.uid() = assigned_to
  );

create policy "Task creators can delete tasks" on public.tasks
  for delete using (auth.uid() = created_by);

-- Meetups: Group members can view, creators can update/delete
alter table public.meetups enable row level security;

create policy "Group members can view meetups" on public.meetups
  for select using (
    exists (
      select 1 from public.group_members
      where group_members.group_id = meetups.group_id
      and group_members.user_id = auth.uid()
    )
  );

create policy "Group members can create meetups" on public.meetups
  for insert with check (
    exists (
      select 1 from public.group_members
      where group_members.group_id = group_id
      and group_members.user_id = auth.uid()
    ) and auth.uid() = created_by
  );

create policy "Meetup creators can update their meetups" on public.meetups
  for update using (auth.uid() = created_by);

create policy "Meetup creators can delete their meetups" on public.meetups
  for delete using (auth.uid() = created_by);

-- Meetup Participants: Anyone can view, participants can manage their status
alter table public.meetup_participants enable row level security;

create policy "Anyone can view meetup participants" on public.meetup_participants
  for select using (auth.role() = 'authenticated');

create policy "Users can RSVP to meetups" on public.meetup_participants
  for insert with check (auth.uid() = user_id);

create policy "Users can update their RSVP" on public.meetup_participants
  for update using (auth.uid() = user_id);

create policy "Users can cancel their RSVP" on public.meetup_participants
  for delete using (auth.uid() = user_id);

-- Triggers for updated_at timestamps
create or replace function public.handle_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

create trigger handle_users_updated_at
  before update on public.users
  for each row execute procedure public.handle_updated_at();

create trigger handle_groups_updated_at
  before update on public.groups
  for each row execute procedure public.handle_updated_at();

create trigger handle_tasks_updated_at
  before update on public.tasks
  for each row execute procedure public.handle_updated_at();

create trigger handle_meetups_updated_at
  before update on public.meetups
  for each row execute procedure public.handle_updated_at();
