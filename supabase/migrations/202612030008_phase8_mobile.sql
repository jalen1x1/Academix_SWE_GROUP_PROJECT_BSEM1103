create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid references public.institutions(id) on delete cascade,
  recipient_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  body text not null,
  route text,
  category text not null,
  is_read boolean not null default false,
  read_at timestamptz,
  created_at timestamptz not null default now(),
  check (btrim(title) <> ''),
  check (btrim(body) <> ''),
  check (category in ('academic', 'result', 'appeal', 'transcript', 'security', 'system'))
);

create table if not exists public.notification_preferences (
  user_id uuid primary key references auth.users(id) on delete cascade,
  institution_id uuid references public.institutions(id) on delete cascade,
  push_enabled boolean not null default true,
  email_enabled boolean not null default true,
  in_app_enabled boolean not null default true,
  categories jsonb not null default '{"academic":true,"result":true,"appeal":true,"transcript":true,"security":true,"system":true}'::jsonb,
  updated_at timestamptz not null default now()
);

create table if not exists public.active_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  institution_id uuid references public.institutions(id) on delete cascade,
  device_name text,
  platform text,
  ip_address inet,
  last_seen_at timestamptz not null default now(),
  revoked_at timestamptz,
  created_at timestamptz not null default now(),
  check (platform is null or platform in ('android', 'ios', 'web', 'windows', 'macos', 'linux'))
);

create table if not exists public.feature_flags (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid references public.institutions(id) on delete cascade,
  key text not null,
  enabled boolean not null default false,
  configuration jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  unique(institution_id, key)
);

create table if not exists public.push_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  provider text not null,
  token_hash text not null,
  platform text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(user_id, token_hash),
  check (provider in ('fcm', 'apns', 'web_push')),
  check (platform in ('android', 'ios', 'web'))
);

create index if not exists idx_notifications_recipient on public.notifications(recipient_id, is_read, created_at desc);
create index if not exists idx_active_sessions_user on public.active_sessions(user_id, revoked_at);
create index if not exists idx_push_tokens_user on public.push_tokens(user_id, is_active);

alter table public.notifications enable row level security;
alter table public.notification_preferences enable row level security;
alter table public.active_sessions enable row level security;
alter table public.feature_flags enable row level security;
alter table public.push_tokens enable row level security;

create policy notifications_owner on public.notifications for all using (
  recipient_id = auth.uid()
) with check (
  recipient_id = auth.uid()
);

create policy notification_preferences_owner on public.notification_preferences for all using (
  user_id = auth.uid()
) with check (
  user_id = auth.uid()
);

create policy active_sessions_owner on public.active_sessions for all using (
  user_id = auth.uid()
) with check (
  user_id = auth.uid()
);

create policy feature_flags_read on public.feature_flags for select using (
  institution_id is null
  or institution_id = public.current_institution_id()
);

create policy feature_flags_admin on public.feature_flags for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy push_tokens_owner on public.push_tokens for all using (
  user_id = auth.uid()
) with check (
  user_id = auth.uid()
);

create or replace function public.revoke_active_session(p_session_id uuid)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  v_owner_id uuid;
begin
  select user_id into v_owner_id
  from public.active_sessions
  where id = p_session_id
  for update;

  if not found then
    raise exception 'Session not found.';
  end;
  if v_owner_id <> auth.uid()
     and not public.has_role('system_administrator') then
    raise exception 'Session revocation permission required.';
  end;

  update public.active_sessions
  set revoked_at = now(), last_seen_at = now()
  where id = p_session_id;

  perform public.record_audit_event(
    public.current_institution_id(),
    'session_revoked',
    'active_session',
    p_session_id::text
  );
  return true;
end;
$$;

create or replace function public.save_notification_preferences(
  p_push_enabled boolean,
  p_email_enabled boolean,
  p_in_app_enabled boolean
)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
begin
  if v_user_id is null then
    raise exception 'Authentication required.';
  end;

  insert into public.notification_preferences (
    user_id, institution_id,
    push_enabled, email_enabled, in_app_enabled, updated_at
  ) values (
    v_user_id,
    public.current_institution_id(),
    p_push_enabled,
    p_email_enabled,
    p_in_app_enabled,
    now()
  )
  on conflict (user_id) do update
  set push_enabled = excluded.push_enabled,
      email_enabled = excluded.email_enabled,
      in_app_enabled = excluded.in_app_enabled,
      institution_id = excluded.institution_id,
      updated_at = now();

  return true;
end;
$$;

create or replace function public.mark_notification_read(p_notification_id uuid)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  v_recipient_id uuid;
begin
  select recipient_id into v_recipient_id
  from public.notifications
  where id = p_notification_id
  for update;

  if not found then
    raise exception 'Notification not found.';
  end;
  if v_recipient_id <> auth.uid() then
    raise exception 'Notification access denied.';
  end;

  update public.notifications
  set is_read = true, read_at = now()
  where id = p_notification_id;
  return true;
end;
$$;

revoke insert, update, delete on public.notifications from authenticated;
revoke insert, update, delete on public.notification_preferences from authenticated;
revoke insert, update, delete on public.active_sessions from authenticated;
revoke insert, update, delete on public.push_tokens from authenticated;
