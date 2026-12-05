-- 016 deleted whoever sat on teams 14 and 15 at migrate time. If those seats had
-- been swapped, Player 26–29 could still be on the remaining 13 teams. Cap the
-- roster at 26 by removing those leftover numbered placeholders (and any stray
-- high ids / empty teams 14–15).

update matches set team_a = null where team_a in (14, 15);
update matches set team_b = null where team_b in (14, 15);

delete from players
where id >= 27
   or name ~* '^[[:space:]]*player[[:space:]]*(2[6-9]|30)[[:space:]]*$';

delete from players where team_id in (14, 15);
delete from teams where id in (14, 15);

-- Keep Team 10 on Blue (C) pos 4 if 016 already moved it; no-op otherwise.
update teams set pool = 'C', pool_pos = 4 where id = 10 and (pool <> 'C' or pool_pos <> 4);

update settings set version = version + 1, updated_at = now() where id = 1;
