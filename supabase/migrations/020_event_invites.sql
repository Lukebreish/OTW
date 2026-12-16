-- Invite-only nights and per-event time zones.
-- invite_only = true: the card shows a "By invitation" tag and its button reads
-- "Request an invite →", opening ticket_url (e.g. /events/altitude/apply/) in
-- the same tab. timezone: IANA zone the date and time are shown in, so a
-- night in Lebanon reads in Beirut time. Existing rows keep Brussels.

alter table events add column if not exists invite_only boolean not null default false;
alter table events add column if not exists timezone text not null default 'Europe/Brussels';
