# Backend schema

There are two databases. The phone holds every record. Supabase holds six small tables. None of them holds anything from a user's records that we can read. Only `feedback` and `waitlist`, which are filled from the website, can hold an email address.

## On the phone

Built with Drift and SQLite. Every table also has `created_at`, `updated_at` and a random UUID `id`, unless noted.

| Table | Columns |
| --- | --- |
| people | name, gender, phone, email, address, location_notes, latitude, longitude, avatar_kind, avatar_value, first_visit_on, best_day, best_time, stage, status |
| visits | person_id, happened_at, time_zone, outcome, discussed, next_topic, author_name, cover_id |
| planned_visits | person_id, local_date, local_time, time_zone, state, nudge_minutes |
| reminders | planned_visit_id, offset_minutes, platform_id |
| studies | person_id, publication, lesson, progress_note |
| toolbox_items | title, link, last_used_at |
| visit_items | visit_id, toolbox_item_id, covered |
| voice_notes | visit_id, file_name, seconds |
| ministry_days | local_date, minutes, kind, campaign, note |
| covers | person_id, role, friend_name, end_rule, end_value, state, clear_on |
| shares | server_id, manage_token, person_ids, state, expires_at |
| settings | key, value (no id) |
| drafts | person_id, discussed, next_topic, next_date, next_time, decide_later (no id, one per person) |
| deleted_people | id only, without dates |
| media | name, bytes (no id): pictures and recordings |

`drafts` and `deleted_people` are explained in `docs/decisions/0003-schema-additions.md`, and `media` in `docs/decisions/0005-pictures-and-voice-notes.md`. `voice_notes.file_name`, and `people.avatar_value` for a photo, hold a name in `media`. An empty `planned_visits.nudge_minutes` means the setting.

| Column | Allowed values |
| --- | --- |
| people.stage | return_visit, study |
| people.avatar_kind | emoji, custom_emoji, photo |
| people.status | active, do_not_call, do_not_return, handed_over |
| visits.outcome | met, not_home |
| planned_visits.state | planned, done, moved, cancelled |
| covers.role | owner, friend |
| covers.end_rule | visits, weeks, until_changed, until_owner_returns |
| covers.state | active, ended, handed_back |

**Rules**

- Deleting a person deletes everything linked to them, including recordings, their picture and pending reminders.
- When a person is deleted, only their random record ID is kept on the phone, so an old backup cannot bring them back without asking.
- Do not call clears every field except the pin, the address and the status.
- A name may be empty only for Do not call.
- An item in the toolbox that a visit used cannot be deleted.
- Merging keeps the record with the newer `updated_at`. Two edits to the same visit are both kept and shown to the user.
- Private values such as `manage_token` are never included in a share or an exported backup.

## On Supabase

| Table | Holds | Removed |
| --- | --- | --- |
| shares | Locked package, hashes of two tokens, status | Package when collected or cancelled; row after 7 days |
| push_devices | Browser push address and keys | When turned off, or unused for 180 days |
| push_reminders | Device, random reference, time | When sent, or 2 hours after it was due |
| rate_limits | Scrambled caller reference, hourly count | After 1 day |
| feedback | Kind, message and, only if given, an email address | At the next clean-up once marked handled, or after 12 months |
| waitlist | Email address, trimmed and in small letters, once each, and the date it joined | By hand once everyone has been told and invited, or on request; after 12 months in any case |

There are no user accounts at launch, so no email address is linked to the app, a share or a device.

### Edge Functions

| Function | Called by | Does |
| --- | --- | --- |
| create-share | App | Checks size and rate, stores the locked package |
| claim-share | App | Reserves and returns the package for ten minutes |
| confirm-share | App | Erases the package after it is saved |
| cancel-share | App | Cancels, using the private token on the phone that made the share |
| register-push | Web app | Saves, refreshes or removes a push address |
| sync-reminders | Web app | Replaces that device's list of times |
| send-reminders | Cron only | Sends due reminders and removes them |
| submit-feedback | Website form | Checks origin, rate and size, stores the message |
| join-waitlist | Website form | Checks origin, rate and size, stores the email address |

- Calls from the apps use the `publishable` mode from the [Supabase function guide](https://supabase.com/docs/guides/functions/auth). That key is public, so each function also counts calls against the rate limit, and every one but `create-share` needs a private token or the token from the link.
- `send-reminders` opens only with `cron_key`, which the schedule reads from Vault.
- The two website forms need no key. They accept only `https://resow.lensor.tech` as the origin, have a hidden trap field called `website`, and always answer with a redirect to a fixed page: `/feedback/thanks`, `/feedback/check` or `/feedback/not-sent`, and `/waitlist/joined`, `/waitlist/check` or `/waitlist/not-sent`.
- Joining the waitlist twice gives the same answer as joining once, so nobody can find out who is on it.
- Failed claims all return the same answer, so nobody can learn whether a link exists.
- Rate limits use a keyed hash of the caller's address, never the address itself.
- The three reminder functions are deployed. How they work is in `docs/decisions/0008-reminders-and-hour-goals.md`.

### Version 2: login

Login would add a nullable `owner_id` to `shares` and `push_devices` in a new migration, plus functions to list a person's shares and delete an account. Leave it out until then.

### Migration

This migration passed 27 checks on a test Postgres database. They covered one-time collection, cancelling, expiry, reminders, blocked direct access and device removal. It is in the live project.

```sql
-- Resow server schema. Holds locked packages, push addresses and times only.
-- No table may ever hold a name, address, note, phone number or location.

create table public.shares (
  id uuid primary key default gen_random_uuid(),
  lookup_hash text not null unique check (lookup_hash ~ '^[0-9a-f]{64}$'),
  manage_hash text not null check (manage_hash ~ '^[0-9a-f]{64}$'),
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
create index shares_expiry_idx on public.shares (expires_at);

create table public.push_devices (
  id uuid primary key default gen_random_uuid(),
  manage_hash text not null check (manage_hash ~ '^[0-9a-f]{64}$'),
  endpoint text not null unique check (length(endpoint) <= 2048 and endpoint like 'https://%'),
  p256dh text not null check (length(p256dh) <= 200),
  auth_secret text not null check (length(auth_secret) <= 100),
  created_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now()
);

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

-- Works only with the private token kept on the phone that created the share.
create function public.cancel_share(p_id uuid, p_manage_hash text)
returns boolean
language sql volatile set search_path = '' as $$
  with done as (
    update public.shares s
       set status = 'cancelled', ciphertext = null,
           claim_hash = null, claim_expires_at = null
     where s.id = p_id and s.status in ('waiting', 'claimed')
       and s.manage_hash = p_manage_hash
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
  public.cancel_share(uuid, text), public.take_due_reminders(integer),
  public.hit_rate_limit(text, integer), public.purge_expired()
  from public, anon, authenticated;
grant execute on function
  public.claim_share(text, text), public.confirm_share(text, text),
  public.cancel_share(uuid, text), public.take_due_reminders(integer),
  public.hit_rate_limit(text, integer), public.purge_expired()
  to service_role;
```

### Schedule

The migrations after the one above, all in the live project (Ireland, eu-west-1):

- `20261227174350_feedback.sql` adds the `feedback` table and its removal.
- `20261227174359_hourly_clean_up.sql` erases what has expired, every hour.
- `20261227203000_send_reminders.sql` calls `send-reminders` once a minute, but only when a reminder is due. It reads `project_url` from Vault. It also forgets Cron's own run history after a week.
- `20261227210000_server_keys.sql` makes the keys that only our functions use. The schedule sends `cron_key`, which opens `send-reminders` and nothing else.
- `20261228090000_waitlist.sql` adds the `waitlist` table and its removal. It holds the newest version of `purge_expired`.
