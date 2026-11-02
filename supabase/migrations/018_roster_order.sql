-- Roster order (applied live 2 Nov 2026): Nessø, Luke Breish, KESSENDER, Elements, KÖALIS, Monsi UD, No.ID.
-- Anyone not listed stays at 100 and sorts after.
update public.djs set sort_order = case id
  when 'ness' then 1 when 'luke-breish' then 2 when 'kessender' then 3
  when 'elements' then 4 when 'k-alis' then 5 when 'monsi-ud' then 6 when 'no-id' then 7
end
where id in ('ness','luke-breish','kessender','elements','k-alis','monsi-ud','no-id');
