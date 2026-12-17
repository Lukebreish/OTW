-- Altitude (25.12.2026) guest list for door check-in. Separate from Ops.
-- Rows arrive from the Altitude Google Sheet (Apps Script) when the crew ticks "Paid".
-- No public table access: everything goes through the three functions below.
--   altitude_ticket(code)            → name + ticket type for the guest's own ticket page
--   altitude_door(code, pin, checkin) → crew door check (needs the door PIN)
--   altitude_sync(secret, …)          → called by the sheet script (needs the sync secret)
-- The PIN and sync secret are stored hashed in altitude_secrets and are NOT in this file.

create table if not exists public.altitude_guests (
  code          text primary key,
  name          text not null,
  ticket        text,
  method        text,
  voided        boolean not null default false,
  checked_in_at timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
alter table public.altitude_guests enable row level security;
revoke all on public.altitude_guests from anon, authenticated;

create table if not exists public.altitude_secrets (
  k    text primary key,   -- 'door_pin' | 'sync_secret'
  hash text not null       -- crypt(value, gen_salt('bf'))
);
alter table public.altitude_secrets enable row level security;
revoke all on public.altitude_secrets from anon, authenticated;

create or replace function public.altitude_secret_ok(p_key text, p_value text)
returns boolean language sql stable security definer set search_path = public, extensions as $$
  select exists (select 1 from altitude_secrets s where s.k = p_key and s.hash = crypt(coalesce(p_value, ''), s.hash));
$$;
revoke all on function public.altitude_secret_ok(text, text) from public, anon, authenticated;

-- Guest's own ticket page
create or replace function public.altitude_ticket(p_code text)
returns json language plpgsql stable security definer set search_path = public as $$
declare g altitude_guests;
begin
  select * into g from altitude_guests where code = upper(trim(p_code));
  if not found or g.voided then return json_build_object('valid', false); end if;
  return json_build_object('valid', true, 'name', g.name, 'ticket', g.ticket);
end $$;

-- Crew door check / check-in
create or replace function public.altitude_door(p_code text, p_pin text, p_checkin boolean default false)
returns json language plpgsql volatile security definer set search_path = public as $$
declare g altitude_guests; n_in int; n_all int;
begin
  if not altitude_secret_ok('door_pin', p_pin) then
    perform pg_sleep(0.7);
    return json_build_object('status', 'bad_pin');
  end if;
  select * into g from altitude_guests where code = upper(trim(p_code)) for update;
  select count(*) filter (where checked_in_at is not null), count(*) into n_in, n_all from altitude_guests where not voided;
  if g.code is null then
    return json_build_object('status', 'not_found', 'in', n_in, 'total', n_all);
  end if;
  if g.voided then
    return json_build_object('status', 'void', 'name', g.name, 'in', n_in, 'total', n_all);
  end if;
  if g.checked_in_at is not null then
    return json_build_object('status', 'already', 'name', g.name, 'ticket', g.ticket, 'at', g.checked_in_at, 'in', n_in, 'total', n_all);
  end if;
  if p_checkin then
    update altitude_guests set checked_in_at = now(), updated_at = now() where code = g.code;
    return json_build_object('status', 'checked_in', 'name', g.name, 'ticket', g.ticket, 'in', n_in + 1, 'total', n_all);
  end if;
  return json_build_object('status', 'paid', 'name', g.name, 'ticket', g.ticket, 'in', n_in, 'total', n_all);
end $$;

-- Sheet → guest list (insert/update; unticking Paid voids the ticket)
create or replace function public.altitude_sync(p_secret text, p_code text, p_name text, p_ticket text, p_method text, p_paid boolean)
returns text language plpgsql volatile security definer set search_path = public as $$
begin
  if not altitude_secret_ok('sync_secret', p_secret) then
    perform pg_sleep(0.7);
    return 'bad_secret';
  end if;
  if coalesce(trim(p_code), '') = '' then return 'no_code'; end if;
  insert into altitude_guests (code, name, ticket, method, voided)
  values (upper(trim(p_code)), coalesce(nullif(trim(p_name), ''), 'Guest'), p_ticket, p_method, not coalesce(p_paid, false))
  on conflict (code) do update
    set name = excluded.name, ticket = excluded.ticket, method = excluded.method,
        voided = excluded.voided, updated_at = now();
  return 'ok';
end $$;

revoke all on function public.altitude_ticket(text) from public;
revoke all on function public.altitude_door(text, text, boolean) from public;
revoke all on function public.altitude_sync(text, text, text, text, text, boolean) from public;
grant execute on function public.altitude_ticket(text) to anon, authenticated;
grant execute on function public.altitude_door(text, text, boolean) to anon, authenticated;
grant execute on function public.altitude_sync(text, text, text, text, text, boolean) to anon, authenticated;
