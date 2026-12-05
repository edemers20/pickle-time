-- 018 filled Team 1's two empty seats with blank "Player" rows. Those seats belong
-- to Matt and Michael, whose rows were lost when 016 dropped teams 14 and 15.
update players
set name = 'Matt', updated_at = now()
where id = (select min(id) from players where name = 'Player' and team_id = 1);

update players
set name = 'Michael', updated_at = now()
where id = (select min(id) from players where name = 'Player' and team_id = 1);

update settings set version = version + 1, updated_at = now() where id = 1;
