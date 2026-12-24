
0+9-54321`-- Blood Donor Finder: database setup (Supabase)
-- Run in: Supabase Dashboard -> SQL Editor -> New query -> Run

create extension if not exists postgis with schema extensions;

-- ---------- Types ----------
create type public.blood_group as enum ('A+','A-','B+','B-','AB+','AB-','O+','O-');
create type public.request_status as enum ('open','fulfilled','cancelled','expired');
create type public.match_status as enum ('notified','accepted','declined','donated');
create type public.user_role as enum ('user','admin');

-- ---------- Tables ----------
create table public.app_config (
  key text primary key,
  value text not null
);
-- Confirm the real donation gap with Nepal Red Cross before launch.
insert into public.app_config(key, value) values ('donation_gap_days', '90');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  preferred_locale text not null default 'en' check (preferred_locale in ('en','ne')),
  role public.user_role not null default 'user',
  is_suspended boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.donor_profiles (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  blood_group public.blood_group not null,
  date_of_birth date not null,
  district text,
  location extensions.geography(Point, 4326),
  is_available boolean not null default true,
  last_donation_date date,
  verified boolean not null default false,
  consent_at timestamptz not null,
  updated_at timestamptz not null default now()
);

create table public.blood_requests (
  id uuid primary key default gen_random_uuid(),
  requester_id uuid not null references public.profiles(id) on delete cascade,
  patient_blood_group public.blood_group not null,
  units int not null check (units between 1 and 10),
  hospital_name text not null,
  location extensions.geography(Point, 4326) not null,
  needed_by timestamptz not null,
  urgency text not null default 'normal' check (urgency in ('normal','urgent','critical')),
  note text,
  status public.request_status not null default 'open',
  search_radius_km int not null default 5,
  last_batch_at timestamptz not null default now(),
  expires_at timestamptz not null,
  created_at timestamptz not null default now()
);

create table public.request_matches (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.blood_requests(id) on delete cascade,
  donor_id uuid not null references public.profiles(id) on delete cascade,
  status public.match_status not null default 'notified',
  notified_at timestamptz not null default now(),
  responded_at timestamptz,
  unique (request_id, donor_id)
);

create table public.donations (
  id uuid primary key default gen_random_uuid(),
  donor_id uuid not null references public.profiles(id) on delete cascade,
  request_id uuid references public.blood_requests(id) on delete set null,
  donated_on date not null default current_date,
  confirmed_by uuid references public.profiles(id) on delete set null
);

create table public.device_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  token text not null unique,
  platform text not null check (platform in ('android','ios')),
  updated_at timestamptz not null default now()
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  type text not null,
  payload jsonb not null default '{}',
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  target_id uuid not null references public.profiles(id) on delete cascade,
  request_id uuid references public.blood_requests(id) on delete set null,
  reason text not null,
  status text not null default 'open' check (status in ('open','reviewed','dismissed')),
  created_at timestamptz not null default now()
);

create table public.blocks (
  blocker_id uuid not null references public.profiles(id) on delete cascade,
  blocked_id uuid not null references public.profiles(id) on delete cascade,
  primary key (blocker_id, blocked_id),
  check (blocker_id <> blocked_id)
);

-- ---------- Indexes ----------
create index donor_location_idx on public.donor_profiles using gist (location);
create index donor_group_idx on public.donor_profiles (blood_group, is_available);
create index request_location_idx on public.blood_requests using gist (location);
create index request_status_idx on public.blood_requests (status, created_at);
create index match_donor_idx on public.request_matches (donor_id, status);
create index notif_user_idx on public.notifications (user_id, created_at desc);

-- ---------- Helper functions ----------
create or replace function public.is_admin()
returns boolean language sql security definer stable
set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

create or replace function public.is_request_owner(p_request_id uuid)
returns boolean language sql security definer stable
set search_path = public as $$
  select exists (select 1 from public.blood_requests where id = p_request_id and requester_id = auth.uid());
$$;

create or replace function public.is_matched_donor(p_request_id uuid)
returns boolean language sql security definer stable
set search_path = public as $$
  select exists (select 1 from public.request_matches where request_id = p_request_id and donor_id = auth.uid());
$$;

-- Red blood cell compatibility: which donor groups can give to this patient group.
create or replace function public.compatible_donor_groups(p public.blood_group)
returns public.blood_group[] language sql immutable as $$
  select case p
    when 'O-'  then '{O-}'::public.blood_group[]
    when 'O+'  then '{O-,O+}'::public.blood_group[]
    when 'A-'  then '{O-,A-}'::public.blood_group[]
    when 'A+'  then '{O-,O+,A-,A+}'::public.blood_group[]
    when 'B-'  then '{O-,B-}'::public.blood_group[]
    when 'B+'  then '{O-,O+,B-,B+}'::public.blood_group[]
    when 'AB-' then '{O-,A-,B-,AB-}'::public.blood_group[]
    when 'AB+' then '{O-,O+,A-,A+,B-,B+,AB-,AB+}'::public.blood_group[]
  end;
$$;

-- ---------- Triggers ----------
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer
set search_path = public as $$
begin
  insert into public.profiles (id, phone) values (new.id, new.phone)
  on conflict (id) do nothing;
  return new;
end $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create or replace function public.check_adult()
returns trigger language plpgsql as $$
begin
  if new.date_of_birth > (current_date - interval '18 years')::date then
    raise exception 'must_be_18';
  end if;
  new.updated_at := now();
  return new;
end $$;

create trigger donor_profiles_check_adult
  before insert or update on public.donor_profiles
  for each row execute function public.check_adult();

-- ---------- Row Level Security ----------
alter table public.app_config enable row level security;
alter table public.profiles enable row level security;
alter table public.donor_profiles enable row level security;
alter table public.blood_requests enable row level security;
alter table public.request_matches enable row level security;
alter table public.donations enable row level security;
alter table public.device_tokens enable row level security;
alter table public.notifications enable row level security;
alter table public.reports enable row level security;
alter table public.blocks enable row level security;

create policy "read config" on public.app_config for select to authenticated using (true);

create policy "own profile read" on public.profiles for select to authenticated
  using (id = auth.uid() or public.is_admin());
create policy "own profile update" on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

create policy "own donor read" on public.donor_profiles for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy "own donor insert" on public.donor_profiles for insert to authenticated
  with check (user_id = auth.uid());
create policy "own donor update" on public.donor_profiles for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Requests and matches are written only through the functions below.
create policy "requester reads request" on public.blood_requests for select to authenticated
  using (requester_id = auth.uid() or public.is_admin());
create policy "matched donor reads request" on public.blood_requests for select to authenticated
  using (public.is_matched_donor(id));

create policy "donor reads match" on public.request_matches for select to authenticated
  using (donor_id = auth.uid());
create policy "requester reads matches" on public.request_matches for select to authenticated
  using (public.is_request_owner(request_id));

create policy "own donations" on public.donations for select to authenticated
  using (donor_id = auth.uid() or confirmed_by = auth.uid());

create policy "own tokens" on public.device_tokens for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "own notifications read" on public.notifications for select to authenticated
  using (user_id = auth.uid());
create policy "own notifications update" on public.notifications for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "create report" on public.reports for insert to authenticated
  with check (reporter_id = auth.uid());
create policy "admin reads reports" on public.reports for select to authenticated
  using (public.is_admin());

create policy "own blocks read" on public.blocks for select to authenticated
  using (blocker_id = auth.uid());
create policy "own blocks insert" on public.blocks for insert to authenticated
  with check (blocker_id = auth.uid());
create policy "own blocks delete" on public.blocks for delete to authenticated
  using (blocker_id = auth.uid());

-- Column-level limits: users cannot change role, suspension, or verification themselves.
revoke insert, update on public.profiles from authenticated;
grant update (full_name, preferred_locale) on public.profiles to authenticated;

revoke insert, update on public.donor_profiles from authenticated;
grant insert (user_id, blood_group, date_of_birth, district, location, is_available, last_donation_date, consent_at)
  on public.donor_profiles to authenticated;
grant update (blood_group, date_of_birth, district, location, is_available, last_donation_date)
  on public.donor_profiles to authenticated;

revoke insert, update, delete on public.blood_requests from authenticated;
revoke insert, update, delete on public.request_matches from authenticated;
revoke insert, update, delete on public.donations from authenticated;
revoke update on public.notifications from authenticated;
grant update (is_read) on public.notifications to authenticated;

-- ---------- Matching ----------
create or replace function public.run_matching(p_request_id uuid)
returns int language plpgsql security definer
set search_path = public, extensions as $$
declare
  r public.blood_requests;
  v_gap int;
  v_count int;
begin
  select * into r from public.blood_requests where id = p_request_id and status = 'open';
  if not found then return 0; end if;

  if (select count(*) from public.request_matches
      where request_id = r.id and status in ('accepted','donated')) >= r.units then
    return 0;
  end if;

  select coalesce((select value::int from public.app_config where key = 'donation_gap_days'), 90)
    into v_gap;

  with picked as (
    select d.user_id
    from public.donor_profiles d
    join public.profiles p on p.id = d.user_id
    where d.blood_group = any (public.compatible_donor_groups(r.patient_blood_group))
      and d.is_available
      and not p.is_suspended
      and d.user_id <> r.requester_id
      and d.location is not null
      and (d.last_donation_date is null or d.last_donation_date <= current_date - v_gap)
      and ST_DWithin(d.location, r.location, r.search_radius_km * 1000)
      and not exists (select 1 from public.request_matches m
                      where m.request_id = r.id and m.donor_id = d.user_id)
      and not exists (select 1 from public.blocks b
                      where (b.blocker_id = d.user_id and b.blocked_id = r.requester_id)
                         or (b.blocker_id = r.requester_id and b.blocked_id = d.user_id))
    order by d.location <-> r.location
    limit 20
  ), ins as (
    insert into public.request_matches (request_id, donor_id)
    select r.id, user_id from picked
    returning donor_id
  ), notif as (
    insert into public.notifications (user_id, type, payload)
    select donor_id, 'blood_request',
           jsonb_build_object('request_id', r.id,
                              'blood_group', r.patient_blood_group,
                              'urgency', r.urgency)
    from ins
    returning 1
  )
  select count(*) into v_count from ins;

  return v_count;
end $$;

create or replace function public.process_open_requests()
returns void language plpgsql security definer
set search_path = public, extensions as $$
declare
  r record;
  n int;
begin
  update public.blood_requests set status = 'expired'
   where status = 'open' and expires_at < now();

  for r in
    select id from public.blood_requests
    where status = 'open' and last_batch_at <= now() - interval '10 minutes'
  loop
    n := public.run_matching(r.id);
    if n = 0 then
      update public.blood_requests
         set search_radius_km = case when search_radius_km < 10 then 10 else 25 end
       where id = r.id and search_radius_km < 25;
      n := public.run_matching(r.id);
    end if;
    update public.blood_requests set last_batch_at = now() where id = r.id;
  end loop;
end $$;

-- ---------- App functions (called from Flutter with supabase.rpc) ----------
create or replace function public.create_blood_request(
  p_blood_group public.blood_group,
  p_units int,
  p_hospital text,
  p_lat double precision,
  p_lng double precision,
  p_needed_by timestamptz,
  p_urgency text default 'normal',
  p_note text default null
) returns uuid language plpgsql security definer
set search_path = public, extensions as $$
declare v_id uuid;
begin
  if auth.uid() is null then raise exception 'not_authenticated'; end if;
  if exists (select 1 from public.profiles where id = auth.uid() and is_suspended) then
    raise exception 'account_suspended';
  end if;
  if p_units < 1 or p_units > 10 then raise exception 'invalid_units'; end if;
  if (select count(*) from public.blood_requests
      where requester_id = auth.uid() and created_at > now() - interval '24 hours') >= 5 then
    raise exception 'rate_limited';
  end if;

  insert into public.blood_requests
    (requester_id, patient_blood_group, units, hospital_name, location,
     needed_by, urgency, note, expires_at)
  values
    (auth.uid(), p_blood_group, p_units, p_hospital,
     ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography,
     p_needed_by, p_urgency, p_note,
     greatest(p_needed_by, now()) + interval '6 hours')
  returning id into v_id;

  perform public.run_matching(v_id);
  return v_id;
end $$;

create or replace function public.respond_to_request(p_match_id uuid, p_accept boolean)
returns void language plpgsql security definer
set search_path = public as $$
declare
  v_m public.request_matches;
  v_r public.blood_requests;
  v_acc int;
begin
  select * into v_m from public.request_matches
   where id = p_match_id and donor_id = auth.uid();
  if not found then raise exception 'match_not_found'; end if;

  -- Lock the request so two donors cannot both take the last unit.
  select * into v_r from public.blood_requests where id = v_m.request_id for update;
  if v_r.status <> 'open' then raise exception 'request_closed'; end if;
  if v_m.status <> 'notified' then raise exception 'already_responded'; end if;

  if p_accept then
    select count(*) into v_acc from public.request_matches
     where request_id = v_r.id and status in ('accepted','donated');
    if v_acc >= v_r.units then raise exception 'request_full'; end if;

    update public.request_matches set status = 'accepted', responded_at = now()
     where id = v_m.id;
    insert into public.notifications (user_id, type, payload)
    values (v_r.requester_id, 'donor_accepted',
            jsonb_build_object('request_id', v_r.id, 'match_id', v_m.id));
  else
    update public.request_matches set status = 'declined', responded_at = now()
     where id = v_m.id;
  end if;
end $$;

-- Phone number is shown only to the two people of an accepted match.
create or replace function public.get_contact(p_match_id uuid)
returns table (full_name text, phone text) language plpgsql security definer
set search_path = public as $$
declare
  v_m public.request_matches;
  v_r public.blood_requests;
  v_other uuid;
begin
  select * into v_m from public.request_matches where id = p_match_id;
  if not found or v_m.status not in ('accepted','donated') then
    raise exception 'not_allowed';
  end if;
  select * into v_r from public.blood_requests where id = v_m.request_id;

  if auth.uid() = v_m.donor_id then v_other := v_r.requester_id;
  elsif auth.uid() = v_r.requester_id then v_other := v_m.donor_id;
  else raise exception 'not_allowed';
  end if;

  if exists (select 1 from public.blocks b
             where (b.blocker_id = v_m.donor_id and b.blocked_id = v_r.requester_id)
                or (b.blocker_id = v_r.requester_id and b.blocked_id = v_m.donor_id)) then
    raise exception 'not_allowed';
  end if;

  return query select p.full_name, p.phone from public.profiles p where p.id = v_other;
end $$;

create or replace function public.mark_donated(p_match_id uuid)
returns void language plpgsql security definer
set search_path = public as $$
declare
  v_m public.request_matches;
  v_r public.blood_requests;
begin
  select m.* into v_m
    from public.request_matches m
    join public.blood_requests r on r.id = m.request_id
   where m.id = p_match_id and r.requester_id = auth.uid() and m.status = 'accepted';
  if not found then raise exception 'not_allowed'; end if;

  select * into v_r from public.blood_requests where id = v_m.request_id for update;

  update public.request_matches set status = 'donated' where id = v_m.id;
  insert into public.donations (donor_id, request_id, confirmed_by)
  values (v_m.donor_id, v_m.request_id, auth.uid());
  update public.donor_profiles set last_donation_date = current_date
   where user_id = v_m.donor_id;

  if (select count(*) from public.request_matches
      where request_id = v_r.id and status = 'donated') >= v_r.units then
    update public.blood_requests set status = 'fulfilled' where id = v_r.id;
  end if;

  insert into public.notifications (user_id, type, payload)
  values (v_m.donor_id, 'donation_confirmed', jsonb_build_object('request_id', v_r.id));
end $$;

create or replace function public.close_request(p_request_id uuid, p_status public.request_status)
returns void language plpgsql security definer
set search_path = public as $$
begin
  if p_status not in ('cancelled','fulfilled') then raise exception 'invalid_status'; end if;
  update public.blood_requests set status = p_status
   where id = p_request_id and requester_id = auth.uid() and status = 'open';
  if not found then raise exception 'not_allowed'; end if;
end $$;

-- Home screen list: no names, no phone numbers, rounded distance only.
create or replace function public.nearby_requests(
  p_lat double precision, p_lng double precision, p_radius_km int default 25
) returns table (
  id uuid, patient_blood_group public.blood_group, hospital_name text,
  urgency text, needed_by timestamptz, distance_km numeric
) language sql security definer stable
set search_path = public, extensions as $$
  select r.id, r.patient_blood_group, r.hospital_name, r.urgency, r.needed_by,
         round((ST_Distance(r.location,
                ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography) / 1000)::numeric, 1)
  from public.blood_requests r
  where auth.uid() is not null
    and r.status = 'open'
    and r.requester_id <> auth.uid()
    and ST_DWithin(r.location, ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography,
                   least(p_radius_km, 50) * 1000)
    and not exists (select 1 from public.blocks b
                    where (b.blocker_id = auth.uid() and b.blocked_id = r.requester_id)
                       or (b.blocker_id = r.requester_id and b.blocked_id = auth.uid()))
  order by r.created_at desc
  limit 50;
$$;

-- Admin functions
create or replace function public.admin_verify_donor(p_user uuid, p_verified boolean)
returns void language plpgsql security definer
set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'not_allowed'; end if;
  update public.donor_profiles set verified = p_verified where user_id = p_user;
end $$;

create or replace function public.admin_set_suspended(p_user uuid, p_suspended boolean)
returns void language plpgsql security definer
set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'not_allowed'; end if;
  update public.profiles set is_suspended = p_suspended where id = p_user;
end $$;

-- ---------- Function permissions ----------
revoke execute on function public.run_matching(uuid) from public, anon, authenticated;
revoke execute on function public.process_open_requests() from public, anon, authenticated;

revoke execute on function
  public.create_blood_request(public.blood_group, int, text, double precision, double precision, timestamptz, text, text),
  public.respond_to_request(uuid, boolean),
  public.get_contact(uuid),
  public.mark_donated(uuid),
  public.close_request(uuid, public.request_status),
  public.nearby_requests(double precision, double precision, int),
  public.admin_verify_donor(uuid, boolean),
  public.admin_set_suspended(uuid, boolean)
from public, anon;

grant execute on function
  public.create_blood_request(public.blood_group, int, text, double precision, double precision, timestamptz, text, text),
  public.respond_to_request(uuid, boolean),
  public.get_contact(uuid),
  public.mark_donated(uuid),
  public.close_request(uuid, public.request_status),
  public.nearby_requests(double precision, double precision, int),
  public.admin_verify_donor(uuid, boolean),
  public.admin_set_suspended(uuid, boolean)
to authenticated;

-- ---------- Realtime (live accept count) ----------
alter publication supabase_realtime add table public.request_matches;
alter publication supabase_realtime add table public.blood_requests;
alter publication supabase_realtime add table public.notifications;
