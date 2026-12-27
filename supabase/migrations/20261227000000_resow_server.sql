-- Resow server schema. Holds locked packages, push addresses and times only.
-- No table may ever hold a name, address, note, phone number or location.

create table public.shares (
  id uuid primary key default gen_random_uuid(),
  lookup_hash text not null unique check (lookup_hash ~ '^[0-9a-f]{64}$'),
  manage_hash text not null check (manage_hash ~ '^[0-9a-f]{64}$'),
  owner_id uuid references auth.users (id) on delete cascade,
  kind text not null check (kind in ('share', 'handover', 'hand_back')),
  status text not null default 'waiting'
    check (status in ('waiting', 'claimed', 'collected', 'cancelled')),
  ciphertext text check (length(ciphertext) between 1 and 1400000),
  claim_hash text check (claim_hash ~ '^[0-9a-f]{64}$'),
  claim_expires_at timestamptz,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default now() + interval '7 days',
  check (expires_at <= created_at + interval '7 days'),
  check ((status in ('waiting', 'claimed')) = (ciphertext is not null))
);
create index shares_owner_idx on public.shares (owner_id) where owner_id is not null;
create index shares_expiry_idx on public.shares (expires_at);

create table public.push_devices (
  id uuid primary key default gen_random_uuid(),
  manage_hash text not null check (manage_hash ~ '^[0-9a-f]{64}$'),
  owner_id uuid references auth.users (id) on delete cascade,
  endpoint text not null unique check (length(endpoint) <= 2048 and endpoint like 'https://%'),
  p256dh text not null check (length(p256dh) <= 200),
  auth_secret text not null check (length(auth_secret) <= 100),
  created_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now()
);
create index push_devices_owner_idx on public.push_devices (owner_id) where owner_id is not null;

create table public.push_reminders (
  id uuid primary key default gen_random_uuid(),
  device_id uuid not null references public.push_devices (id) on delete cascade,
  client_ref uuid not null,
  send_at timestamptz not null,
  locked_until timestamptz,
  attempts smallint not null default 0,
  unique (device_id, client_ref)
);
create index push_reminders_due_idx on public.push_reminders (send_at);

create table public.rate_limits (
  key_hash text not null,
  window_start timestamptz not null,
  hits integer not null default 1,
  primary key (key_hash, window_start)
);

-- Apps never touch these tables. Only Edge Functions do, with the secret key.
alter table public.shares enable row level security;
alter table public.push_devices enable row level security;
alter table public.push_reminders enable row level security;
alter table public.rate_limits enable row level security;
revoke all on public.shares, public.push_devices, public.push_reminders, public.rate_limits
  from anon, authenticated;
grant select, insert, update, delete
  on public.shares, public.push_devices, public.push_reminders, public.rate_limits
  to service_role;

-- Reserve a package for ten minutes. A failed download can be tried again.
create function public.claim_share(p_lookup_hash text, p_claim_hash text)
returns table (share_kind text, package text)
language sql volatile set search_path = '' as $$
  update public.shares s
     set status = 'claimed',
         claim_hash = p_claim_hash,
         claim_expires_at = now() + interval '10 minutes'
   where s.lookup_hash = p_lookup_hash
     and s.expires_at > now()
     and (s.status = 'waiting'
          or (s.status = 'claimed'
              and (s.claim_expires_at < now() or s.claim_hash = p_claim_hash)))
  returning s.kind, s.ciphertext;
$$;

-- The phone calls this only after saving. It erases the package.
create function public.confirm_share(p_lookup_hash text, p_claim_hash text)
returns boolean
language sql volatile set search_path = '' as $$
  with done as (
    update public.shares s
       set status = 'collected', ciphertext = null,
           claim_hash = null, claim_expires_at = null
     where s.lookup_hash = p_lookup_hash
       and s.status = 'claimed' and s.claim_hash = p_claim_hash
    returning 1)
  select exists (select 1 from done);
$$;

-- Works with the phone's private token, or for the signed-in owner.
create function public.cancel_share(p_id uuid, p_manage_hash text, p_owner uuid)
returns boolean
language sql volatile set search_path = '' as $$
  with done as (
    update public.shares s
       set status = 'cancelled', ciphertext = null,
           claim_hash = null, claim_expires_at = null
     where s.id = p_id and s.status in ('waiting', 'claimed')
       and (s.manage_hash = p_manage_hash or s.owner_id = p_owner)
    returning 1)
  select exists (select 1 from done);
$$;

-- Hand out due reminders once each, even if two workers run together.
create function public.take_due_reminders(p_limit integer default 200)
returns table (reminder_id uuid, ref uuid, device uuid, push_endpoint text,
               push_p256dh text, push_auth text)
language sql volatile set search_path = '' as $$
  with due as (
    select r.id from public.push_reminders r
     where r.send_at <= now() and r.send_at > now() - interval '2 hours'
       and (r.locked_until is null or r.locked_until < now())
       and r.attempts < 3
     order by r.send_at limit least(p_limit, 500)
     for update skip locked),
  taken as (
    update public.push_reminders r
       set locked_until = now() + interval '5 minutes', attempts = r.attempts + 1
      from due where r.id = due.id
    returning r.id, r.client_ref, r.device_id)
  select t.id, t.client_ref, d.id, d.endpoint, d.p256dh, d.auth_secret
    from taken t join public.push_devices d on d.id = t.device_id;
$$;

create function public.hit_rate_limit(p_key_hash text, p_max integer)
returns boolean
language sql volatile set search_path = '' as $$
  insert into public.rate_limits as r (key_hash, window_start)
  values (p_key_hash, date_trunc('hour', now()))
  on conflict (key_hash, window_start) do update set hits = r.hits + 1
  returning r.hits > p_max;
$$;

create function public.purge_expired()
returns void
language sql volatile set search_path = '' as $$
  delete from public.shares where expires_at < now();
  delete from public.push_reminders where send_at < now() - interval '2 hours';
  delete from public.push_devices where last_seen_at < now() - interval '180 days';
  delete from public.rate_limits where window_start < now() - interval '1 day';
$$;

revoke execute on function
  public.claim_share(text, text), public.confirm_share(text, text),
  public.cancel_share(uuid, text, uuid), public.take_due_reminders(integer),
  public.hit_rate_limit(text, integer), public.purge_expired()
  from public, anon, authenticated;
grant execute on function
  public.claim_share(text, text), public.confirm_share(text, text),
  public.cancel_share(uuid, text, uuid), public.take_due_reminders(integer),
  public.hit_rate_limit(text, integer), public.purge_expired()
  to service_role;
