-- Run AFTER 001_init.sql. Widens the search and sends the next donor batch every 10 minutes.
create extension if not exists pg_cron;

select cron.schedule(
  'process-open-requests',
  '*/10 * * * *',
  $$ select public.process_open_requests(); $$
);
