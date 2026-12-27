-- Sends web reminders: once a minute, and only when one is due. The next migration changes which key it sends.
-- 'project_url', the public address of the project, is put in Vault by hand once.
create extension if not exists pg_net with schema extensions;

select cron.schedule('send-reminders', '* * * * *', $$
  select net.http_post(
    url := (select decrypted_secret from vault.decrypted_secrets where name = 'project_url')
           || '/functions/v1/send-reminders',
    headers := jsonb_build_object('Content-Type', 'application/json', 'apikey', key.decrypted_secret),
    body := '{}'::jsonb)
  from vault.decrypted_secrets as key
  where key.name = 'secret_key'
    and exists (select 1 from public.push_reminders where send_at <= now());
$$);

-- Cron keeps a line for every run. A week is enough to look into a problem.
select cron.schedule('forget-old-runs', '43 3 * * *', $$
  delete from cron.job_run_details where end_time < now() - interval '7 days';
$$);
