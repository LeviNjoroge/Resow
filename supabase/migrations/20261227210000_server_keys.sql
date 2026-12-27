-- The keys only our own functions use. The database makes them itself and keeps them in Vault, so nobody has to
-- copy them and nobody sees them. The pair for push messages is made by send-reminders on its first run.
do $$
declare wanted text;
begin
  foreach wanted in array array['push_hash_key', 'feedback_hash_key', 'cron_key'] loop
    if not exists (select 1 from vault.secrets where name = wanted) then
      perform vault.create_secret(encode(extensions.gen_random_bytes(32), 'hex'), wanted);
    end if;
  end loop;
end $$;

create or replace function public.server_key(p_name text)
returns text
language sql stable security definer set search_path = '' as $$
  select decrypted_secret from vault.decrypted_secrets
   where name = p_name
     and p_name in ('push_hash_key', 'feedback_hash_key', 'cron_key', 'vapid_public_key', 'vapid_private_key');
$$;

-- Keeps the first pair for ever: new keys would turn reminders off for everyone.
create or replace function public.save_push_keys(p_public text, p_private text)
returns void
language plpgsql volatile security definer set search_path = '' as $$
begin
  if p_public !~ '^[A-Za-z0-9_-]{87}$' or p_private !~ '^[A-Za-z0-9_-]{43}$' then
    raise exception 'not a pair of keys';
  end if;
  perform pg_advisory_xact_lock(hashtext('save_push_keys'));
  if exists (select 1 from vault.secrets where name in ('vapid_public_key', 'vapid_private_key')) then return; end if;
  perform vault.create_secret(p_private, 'vapid_private_key');
  perform vault.create_secret(p_public, 'vapid_public_key');
end $$;

revoke all on function public.server_key(text) from public, anon, authenticated;
revoke all on function public.save_push_keys(text, text) from public, anon, authenticated;
grant execute on function public.server_key(text) to service_role;
grant execute on function public.save_push_keys(text, text) to service_role;

-- As before, but with a key that opens nothing except send-reminders.
select cron.schedule('send-reminders', '* * * * *', $$
  select net.http_post(
    url := (select decrypted_secret from vault.decrypted_secrets where name = 'project_url')
           || '/functions/v1/send-reminders',
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-cron-key', key.decrypted_secret),
    body := '{}'::jsonb)
  from vault.decrypted_secrets as key
  where key.name = 'cron_key'
    and exists (select 1 from public.push_reminders where send_at <= now());
$$);
