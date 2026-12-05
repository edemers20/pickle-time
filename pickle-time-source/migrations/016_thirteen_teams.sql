-- Cap the draw at 13 teams / 26 players (drop teams 14 and 15).
-- Groups: Red 5 on Court 1, Green 4 on Court 2, Blue 4 on Court 3.
-- Courts 2 and 3 finish a 4-team round robin in 6 rounds (3 games each), then
-- switch across courts for rounds 7 and 8 so everyone gets a 4th game. Court 1
-- runs the full 5-team round robin across all 10 rounds.

-- Drop the last two pairs (players 27-30).
update matches set team_a = null where team_a in (14, 15);
update matches set team_b = null where team_b in (14, 15);
delete from players where team_id in (14, 15);
delete from teams where id in (14, 15);

-- Move Team 10 from Green (B) to Blue (C) so groups are 5 / 4 / 4.
update teams set pool = 'C', pool_pos = 4 where id = 10;

-- Rebuild group-play games for the new sizes.
delete from matches where phase = 'pool';

insert into matches (code, phase, pool, label, round, court, start_min, team_a, team_b) values
  -- Red group (5 teams): full round robin, Court 1
  ('A-R1',  'pool', 'A', 'Red group, Round 1',  1, 1, 10,  1, 2),
  ('A-R2',  'pool', 'A', 'Red group, Round 2',  2, 1, 20,  3, 4),
  ('A-R3',  'pool', 'A', 'Red group, Round 3',  3, 1, 30,  1, 5),
  ('A-R4',  'pool', 'A', 'Red group, Round 4',  4, 1, 40,  2, 3),
  ('A-R5',  'pool', 'A', 'Red group, Round 5',  5, 1, 50,  4, 5),
  ('A-R6',  'pool', 'A', 'Red group, Round 6',  6, 1, 60,  1, 3),
  ('A-R7',  'pool', 'A', 'Red group, Round 7',  7, 1, 70,  2, 5),
  ('A-R8',  'pool', 'A', 'Red group, Round 8',  8, 1, 80,  1, 4),
  ('A-R9',  'pool', 'A', 'Red group, Round 9',  9, 1, 90,  3, 5),
  ('A-R10', 'pool', 'A', 'Red group, Round 10', 10, 1, 100, 2, 4),

  -- Green group (4 teams): round robin rounds 1-6, Court 2
  ('B-R1', 'pool', 'B', 'Green group, Round 1', 1, 2, 10, 6, 7),
  ('B-R2', 'pool', 'B', 'Green group, Round 2', 2, 2, 20, 8, 9),
  ('B-R3', 'pool', 'B', 'Green group, Round 3', 3, 2, 30, 6, 8),
  ('B-R4', 'pool', 'B', 'Green group, Round 4', 4, 2, 40, 7, 9),
  ('B-R5', 'pool', 'B', 'Green group, Round 5', 5, 2, 50, 6, 9),
  ('B-R6', 'pool', 'B', 'Green group, Round 6', 6, 2, 60, 7, 8),

  -- Blue group (4 teams): round robin rounds 1-6, Court 3
  ('C-R1', 'pool', 'C', 'Blue group, Round 1', 1, 3, 10, 10, 11),
  ('C-R2', 'pool', 'C', 'Blue group, Round 2', 2, 3, 20, 12, 13),
  ('C-R3', 'pool', 'C', 'Blue group, Round 3', 3, 3, 30, 10, 12),
  ('C-R4', 'pool', 'C', 'Blue group, Round 4', 4, 3, 40, 11, 13),
  ('C-R5', 'pool', 'C', 'Blue group, Round 5', 5, 3, 50, 10, 13),
  ('C-R6', 'pool', 'C', 'Blue group, Round 6', 6, 3, 60, 11, 12),

  -- Crossover 4th games: Green and Blue switch courts for rounds 7-8
  ('X-R7A', 'pool', null, 'Crossover, Round 7', 7, 2, 70, 6, 10),
  ('X-R7B', 'pool', null, 'Crossover, Round 7', 7, 3, 70, 9, 13),
  ('X-R8A', 'pool', null, 'Crossover, Round 8', 8, 2, 80, 7, 11),
  ('X-R8B', 'pool', null, 'Crossover, Round 8', 8, 3, 80, 8, 12);

update teams set seed = null;
update teams set name = 'Team ' || id where id between 1 and 13;

update settings set version = version + 1, updated_at = now() where id = 1;
