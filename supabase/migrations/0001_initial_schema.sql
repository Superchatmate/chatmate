-- Chatmate initial schema. Apply in Supabase SQL Editor.
create extension if not exists pgcrypto;

create type public.app_role as enum ('user','moderator','super_admin');
create type public.account_status as enum ('active','suspended','banned','pending_deletion');
create type public.report_status as enum ('open','under_review','resolved','dismissed');
create type public.conversation_kind as enum ('direct','random');
create type public.group_visibility as enum ('public','private');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null unique check (username ~ '^[a-zA-Z0-9_]{3,24}$'),
  display_name text,
  bio text check (char_length(bio) <= 500),
  avatar_path text,
  status public.account_status not null default 'active',
  is_profile_public boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role public.app_role not null default 'user',
  created_at timestamptz not null default now()
);

-- Create a profile and ordinary-user role automatically after verified signup.
-- Username is collected as auth user metadata by the signup form.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  requested_username text;
begin
  requested_username := lower(coalesce(new.raw_user_meta_data ->> 'username', ''));
  if requested_username !~ '^[a-z0-9_]{3,24}$' then
    requested_username := 'member_' || substr(replace(new.id::text, '-', ''), 1, 10);
  end if;

  insert into public.profiles (id, username, display_name)
  values (new.id, requested_username, requested_username)
  on conflict (id) do nothing;

  insert into public.user_roles (user_id, role)
  values (new.id, 'user')
  on conflict (user_id) do nothing;

  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

create table public.user_photos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  storage_path text not null,
  is_approved boolean not null default false,
  created_at timestamptz not null default now(),
  unique(user_id, storage_path)
);

create table public.likes (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid not null references public.profiles(id) on delete cascade,
  target_id uuid not null references public.profiles(id) on delete cascade,
  is_like boolean not null,
  created_at timestamptz not null default now(),
  unique(actor_id,target_id),
  check(actor_id <> target_id)
);

create table public.matches (
  id uuid primary key default gen_random_uuid(),
  user_one uuid not null references public.profiles(id) on delete cascade,
  user_two uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  check(user_one < user_two),
  unique(user_one,user_two)
);

create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  kind public.conversation_kind not null default 'direct',
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create table public.conversation_members (
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key(conversation_id,user_id)
);

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid references public.profiles(id) on delete set null,
  body text not null check(char_length(body) between 1 and 5000),
  created_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table public.groups (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references public.profiles(id) on delete set null,
  name text not null check(char_length(name) between 2 and 80),
  description text check(char_length(description) <= 500),
  visibility public.group_visibility not null default 'public',
  created_at timestamptz not null default now()
);

create table public.group_members (
  group_id uuid not null references public.groups(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  role text not null default 'member' check(role in ('member','moderator','owner')),
  joined_at timestamptz not null default now(),
  primary key(group_id,user_id)
);

create table public.group_messages (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.groups(id) on delete cascade,
  sender_id uuid references public.profiles(id) on delete set null,
  body text not null check(char_length(body) between 1 and 5000),
  created_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table public.blocks (
  blocker_id uuid not null references public.profiles(id) on delete cascade,
  blocked_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(blocker_id,blocked_id),
  check(blocker_id <> blocked_id)
);

create table public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  reported_user_id uuid references public.profiles(id) on delete set null,
  message_id uuid references public.messages(id) on delete set null,
  group_id uuid references public.groups(id) on delete set null,
  reason text not null check(char_length(reason) between 3 and 120),
  details text check(char_length(details) <= 2000),
  status public.report_status not null default 'open',
  created_at timestamptz not null default now()
);

create table public.moderation_actions (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(id) on delete set null,
  target_user_id uuid references public.profiles(id) on delete set null,
  report_id uuid references public.reports(id) on delete set null,
  action text not null,
  reason text not null,
  created_at timestamptz not null default now()
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  kind text not null,
  payload jsonb not null default '{}'::jsonb,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.admin_audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(id) on delete set null,
  action text not null,
  target_type text not null,
  target_id text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index profiles_username_idx on public.profiles (username);
create index profiles_status_created_idx on public.profiles (status, created_at desc);
create index likes_target_idx on public.likes (target_id, created_at desc);
create index messages_conversation_created_idx on public.messages (conversation_id, created_at desc);
create index group_messages_group_created_idx on public.group_messages (group_id, created_at desc);
create index reports_status_created_idx on public.reports (status, created_at desc);
create index notifications_user_created_idx on public.notifications (user_id, created_at desc);

create function public.has_staff_role()
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.user_roles
    where user_id = (select auth.uid()) and role in ('moderator','super_admin')
  );
$$;

create function public.is_super_admin()
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.user_roles
    where user_id = (select auth.uid()) and role = 'super_admin'
  );
$$;

alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.user_photos enable row level security;
alter table public.likes enable row level security;
alter table public.matches enable row level security;
alter table public.conversations enable row level security;
alter table public.conversation_members enable row level security;
alter table public.messages enable row level security;
alter table public.groups enable row level security;
alter table public.group_members enable row level security;
alter table public.group_messages enable row level security;
alter table public.blocks enable row level security;
alter table public.reports enable row level security;
alter table public.moderation_actions enable row level security;
alter table public.notifications enable row level security;
alter table public.admin_audit_logs enable row level security;

create policy "public profiles readable when visible" on public.profiles for select
using (is_profile_public = true or id = (select auth.uid()) or public.has_staff_role());
create policy "users create own profile" on public.profiles for insert
with check (id = (select auth.uid()));
create policy "users update own profile" on public.profiles for update
using (id = (select auth.uid())) with check (id = (select auth.uid()));

create policy "users read own role" on public.user_roles for select
using (user_id = (select auth.uid()) or public.is_super_admin());
-- Role writes are intentionally not granted to browser users. Bootstrap via SQL editor.

create policy "photos visible to owner or staff" on public.user_photos for select
using (user_id = (select auth.uid()) or (is_approved = true and exists (
  select 1 from public.profiles p where p.id = user_id and p.is_profile_public = true
)) or public.has_staff_role());
create policy "users add own photos" on public.user_photos for insert
with check (user_id = (select auth.uid()));
create policy "users remove own photos" on public.user_photos for delete
using (user_id = (select auth.uid()) or public.is_super_admin());

create policy "likes visible to participants" on public.likes for select
using (actor_id = (select auth.uid()) or target_id = (select auth.uid()) or public.is_super_admin());
create policy "users create own likes" on public.likes for insert
with check (actor_id = (select auth.uid()) and not exists (
  select 1 from public.blocks b where
  (b.blocker_id = actor_id and b.blocked_id = target_id) or
  (b.blocker_id = target_id and b.blocked_id = actor_id)
));
create policy "users update own likes" on public.likes for update
using (actor_id = (select auth.uid())) with check (actor_id = (select auth.uid()));
create policy "users remove own likes" on public.likes for delete
using (actor_id = (select auth.uid()));

create policy "matches visible to participants" on public.matches for select
using (user_one = (select auth.uid()) or user_two = (select auth.uid()) or public.is_super_admin());

create policy "conversation members can view conversations" on public.conversations for select
using (exists(select 1 from public.conversation_members cm where cm.conversation_id = id and cm.user_id = (select auth.uid())));
create policy "users view their own conversation memberships" on public.conversation_members for select
using (user_id = (select auth.uid()));
create policy "members can read messages" on public.messages for select
using (exists(select 1 from public.conversation_members cm where cm.conversation_id = messages.conversation_id and cm.user_id = (select auth.uid())));
create policy "members can send messages as self" on public.messages for insert
with check (sender_id = (select auth.uid()) and exists(
  select 1 from public.conversation_members cm where cm.conversation_id = messages.conversation_id and cm.user_id = (select auth.uid())
));

create policy "public groups readable" on public.groups for select
using (visibility = 'public' or owner_id = (select auth.uid()) or exists(select 1 from public.group_members gm where gm.group_id = id and gm.user_id = (select auth.uid())) or public.has_staff_role());
create policy "authenticated users create groups" on public.groups for insert
with check (owner_id = (select auth.uid()));
create policy "group owners update groups" on public.groups for update
using (owner_id = (select auth.uid()) or public.is_super_admin());
create policy "users view their own group memberships" on public.group_members for select
using (user_id = (select auth.uid()) or public.has_staff_role());
create policy "users join as member" on public.group_members for insert
with check (user_id = (select auth.uid()) and role = 'member');
create policy "users leave own group" on public.group_members for delete
using (user_id = (select auth.uid()) or public.is_super_admin());
create policy "group members read group messages" on public.group_messages for select
using (exists(select 1 from public.group_members gm where gm.group_id = group_id and gm.user_id = (select auth.uid())));
create policy "group members send as self" on public.group_messages for insert
with check (sender_id = (select auth.uid()) and exists(select 1 from public.group_members gm where gm.group_id = group_id and gm.user_id = (select auth.uid())));

create policy "users manage own blocks" on public.blocks for all
using (blocker_id = (select auth.uid())) with check (blocker_id = (select auth.uid()));

create policy "users create reports" on public.reports for insert
with check (reporter_id = (select auth.uid()));
create policy "reporters view own reports and staff view all" on public.reports for select
using (reporter_id = (select auth.uid()) or public.has_staff_role());
create policy "staff update reports" on public.reports for update
using (public.has_staff_role()) with check (public.has_staff_role());

create policy "users see own notifications" on public.notifications for select
using (user_id = (select auth.uid()) or public.is_super_admin());
create policy "users update own notifications" on public.notifications for update
using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create policy "staff view moderation actions" on public.moderation_actions for select
using (public.has_staff_role());
create policy "staff create moderation actions" on public.moderation_actions for insert
with check (public.has_staff_role() and actor_id = (select auth.uid()));
create policy "super admins view audit logs" on public.admin_audit_logs for select
using (public.is_super_admin());
create policy "staff create audit logs" on public.admin_audit_logs for insert
with check (public.has_staff_role() and actor_id = (select auth.uid()));

-- Prevent accidental exposure of auth data; expose only intended public profile columns through RLS.
grant usage on schema public to anon, authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select on public.profiles to anon;
grant select, insert, update, delete on public.likes to authenticated;
grant select on public.matches to authenticated;
grant select on public.conversations, public.conversation_members, public.messages to authenticated;
grant insert on public.messages to authenticated;
grant select, insert, update on public.groups to authenticated;
grant select, insert, delete on public.group_members to authenticated;
grant select, insert on public.group_messages to authenticated;
grant select, insert, delete on public.user_photos to authenticated;
grant select, insert, update, delete on public.blocks to authenticated;
grant select, insert, update on public.reports to authenticated;
grant select, insert on public.moderation_actions, public.admin_audit_logs to authenticated;
grant select, update on public.notifications to authenticated;
grant select on public.user_roles to authenticated;
