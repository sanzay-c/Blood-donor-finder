-- Email OTP login + phone number saved by the user in their profile.
-- Run AFTER 001_init.sql (and 002_cron.sql). Safe to run once.

alter table public.profiles add column if not exists email text;

-- Phone numbers saved earlier in an unsupported format are cleared (the user can enter them again).
update public.profiles set phone = null
 where phone is not null and phone !~ '^\+9779\d{9}$';

alter table public.profiles
  add constraint profiles_phone_format check (phone is null or phone ~ '^\+9779\d{9}$');
create unique index if not exists profiles_phone_unique
  on public.profiles (phone) where phone is not null;

-- New accounts now come from email, so copy the email (not the phone).
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer
set search_path = public as $$
begin
  insert into public.profiles (id, email) values (new.id, new.email)
  on conflict (id) do update set email = excluded.email;
  return new;
end $$;

-- Users may save their own phone number (+9779XXXXXXXXX).
grant update (phone) on public.profiles to authenticated;

-- A phone number is required before becoming a donor or creating a request,
-- because that number is what the other person sees after an accepted match.
create or replace function public.require_phone_for_donor()
returns trigger language plpgsql security definer
set search_path = public as $$
begin
  if not exists (select 1 from public.profiles where id = new.user_id and phone is not null) then
    raise exception 'phone_required';
  end if;
  return new;
end $$;

create trigger donor_profiles_require_phone
  before insert on public.donor_profiles
  for each row execute function public.require_phone_for_donor();

create or replace function public.require_phone_for_request()
returns trigger language plpgsql security definer
set search_path = public as $$
begin
  if not exists (select 1 from public.profiles where id = new.requester_id and phone is not null) then
    raise exception 'phone_required';
  end if;
  return new;
end $$;

create trigger blood_requests_require_phone
  before insert on public.blood_requests
  for each row execute function public.require_phone_for_request();
