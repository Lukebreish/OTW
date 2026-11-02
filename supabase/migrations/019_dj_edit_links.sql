-- Private edit link per DJ (#edit-dj/<token>): the DJ updates their own Instagram, mixes
-- (SoundCloud / Mixcloud / Spotify) and bio. Nothing else on djs can be changed with it.
-- Tokens live in dj_edit_links (team only). Turn a link off with active = false.
-- Run after 018.

create table if not exists public.dj_edit_links (
  dj_id text primary key references public.djs(id) on delete cascade,
  token uuid not null unique default gen_random_uuid(),
  active boolean not null default true,
  created_at timestamptz not null default now()
);
alter table public.dj_edit_links enable row level security;
drop policy if exists "team manages dj edit links" on public.dj_edit_links;
create policy "team manages dj edit links" on public.dj_edit_links for all to authenticated
  using (public.is_team_member()) with check (public.is_team_member());
grant select, insert, update, delete on public.dj_edit_links to authenticated;

-- One link for every DJ, now and in future.
insert into public.dj_edit_links (dj_id) select id from public.djs on conflict do nothing;

create or replace function public.create_dj_edit_link() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.dj_edit_links (dj_id) values (new.id) on conflict do nothing;
  return new;
end $$;
drop trigger if exists djs_edit_link on public.djs;
create trigger djs_edit_link after insert on public.djs for each row execute function public.create_dj_edit_link();

create or replace function public.get_dj_for_edit(p_token uuid) returns jsonb
language sql stable security definer set search_path = '' as $$
  select jsonb_build_object('name', d.name, 'instagram', d.instagram, 'soundcloud', d.soundcloud,
                            'mixcloud', d.mixcloud, 'spotify', d.spotify, 'bio', d.bio)
  from public.dj_edit_links l join public.djs d on d.id = l.dj_id
  where l.token = p_token and l.active;
$$;

create or replace function public.update_dj_via_edit(p_token uuid, p_data jsonb) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_id text;
  v_ig text := left(trim(coalesce(p_data->>'instagram', '')), 200);
  v_sc text := left(trim(coalesce(p_data->>'soundcloud', '')), 300);
  v_mc text := left(trim(coalesce(p_data->>'mixcloud', '')), 300);
  v_sp text := left(trim(coalesce(p_data->>'spotify', '')), 300);
  v_bio text := left(trim(coalesce(p_data->>'bio', '')), 600);
begin
  select dj_id into v_id from public.dj_edit_links where token = p_token and active;
  if v_id is null then raise exception 'This link is not active'; end if;

  -- Instagram: accept a handle or a link.
  if v_ig <> '' and v_ig !~* '^https?://' then
    v_ig := 'https://www.instagram.com/' || regexp_replace(v_ig, '^@', '');
  end if;
  if v_ig <> '' and v_ig !~* '^https://([a-z0-9-]+\.)?instagram\.com/[A-Za-z0-9._/?=&-]+$' then
    raise exception 'Check your Instagram link';
  end if;
  if v_sc <> '' and v_sc !~* '^https://([a-z0-9-]+\.)?(soundcloud\.com|on\.soundcloud\.com)/\S+$' then
    raise exception 'Check your SoundCloud link';
  end if;
  if v_mc <> '' and v_mc !~* '^https://([a-z0-9-]+\.)?mixcloud\.com/\S+$' then
    raise exception 'Check your Mixcloud link';
  end if;
  if v_sp <> '' and v_sp !~* '^https://(open\.spotify\.com|spotify\.link)/\S+$' then
    raise exception 'Check your Spotify link';
  end if;

  update public.djs set instagram = nullif(v_ig, ''), soundcloud = nullif(v_sc, ''),
    mixcloud = nullif(v_mc, ''), spotify = nullif(v_sp, ''), bio = nullif(v_bio, '')
  where id = v_id;
end $$;

revoke all on function public.get_dj_for_edit(uuid) from public;
revoke all on function public.update_dj_via_edit(uuid, jsonb) from public;
grant execute on function public.get_dj_for_edit(uuid) to anon, authenticated;
grant execute on function public.update_dj_via_edit(uuid, jsonb) to anon, authenticated;
