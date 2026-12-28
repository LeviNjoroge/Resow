-- People who asked on the website to hear when Resow is in Google Play. Holds an email address and a date, nothing
-- else, and is not linked to the app, a share, a device or feedback.
-- Once everyone has been told and invited, the owner empties this table.

create table public.waitlist (
  id uuid primary key default gen_random_uuid(),
  email text not null unique
    check (char_length(email) between 5 and 254
           and email = lower(btrim(email))
           and email ~ '^[^\s@]+@[^\s@]+\.[^\s@]+$'),
  joined_at timestamptz not null default now()
);
create index waitlist_joined_idx on public.waitlist (joined_at);

-- Only the join-waitlist function and the owner's dashboard reach it.
alter table public.waitlist enable row level security;
revoke all on public.waitlist from anon, authenticated;
grant select, insert, update, delete on public.waitlist to service_role;

-- The hourly clean-up, as before, plus the waitlist: gone after 12 months in any case.
-- Replacing a function keeps who may run it.
create or replace function public.purge_expired()
returns void
language sql volatile set search_path = '' as $$
  delete from public.shares where expires_at < now();
  delete from public.push_reminders where send_at < now() - interval '2 hours';
  delete from public.push_devices where last_seen_at < now() - interval '180 days';
  delete from public.rate_limits where window_start < now() - interval '1 day';
  delete from public.feedback
   where status = 'handled' or created_at < now() - interval '12 months';
  delete from public.waitlist where joined_at < now() - interval '12 months';
$$;
