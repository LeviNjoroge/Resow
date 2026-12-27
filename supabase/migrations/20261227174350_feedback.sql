-- Feedback sent from the website form. This is the one table that holds words people type and,
-- only if they want a reply, an email address. The form asks them to leave out names, addresses
-- and notes about people they visit. Nothing here is linked to the app, a share or a device.

create table public.feedback (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('idea', 'problem', 'question', 'other')),
  message text not null check (char_length(message) between 1 and 2000 and message ~ '\S'),
  reply_email text check (char_length(reply_email) between 5 and 254
                          and reply_email ~ '^[^\s@]+@[^\s@]+\.[^\s@]+$'),
  status text not null default 'new' check (status in ('new', 'handled')),
  created_at timestamptz not null default now()
);
create index feedback_created_idx on public.feedback (created_at);

-- Only the submit-feedback function and the owner's dashboard reach it.
alter table public.feedback enable row level security;
revoke all on public.feedback from anon, authenticated;
grant select, insert, update, delete on public.feedback to service_role;

-- The hourly clean-up, as before, plus feedback: gone at the next run once it is marked handled,
-- and after 12 months in any case. Replacing a function keeps who may run it.
create or replace function public.purge_expired()
returns void
language sql volatile set search_path = '' as $$
  delete from public.shares where expires_at < now();
  delete from public.push_reminders where send_at < now() - interval '2 hours';
  delete from public.push_devices where last_seen_at < now() - interval '180 days';
  delete from public.rate_limits where window_start < now() - interval '1 day';
  delete from public.feedback
   where status = 'handled' or created_at < now() - interval '12 months';
$$;
