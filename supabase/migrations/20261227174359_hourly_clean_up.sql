-- Erases what has expired, every hour. The sending of web reminders is not scheduled yet.
create extension if not exists pg_cron;
select cron.schedule('purge-expired', '17 * * * *', $$ select public.purge_expired(); $$);
