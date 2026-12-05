-- Repair the 13-team / 26-player draw after 016.
-- 1) Drop leftover high placeholders (and teams 14–15) even if seats were swapped.
-- 2) Force pools to 5 / 4 / 4 (Court 1 Red, Court 2 Green, Court 3 Blue).
-- 3) Rebalance so each of teams 1–13 has exactly two players (extras fill short teams).
-- 4) Rebuild group-play matches for that layout.

-- --- leftover cleanup -------------------------------------------------------
update matches set team_a = null where team_a in (14, 15);
update matches set team_b = null where team_b in (14, 15);

delete from players
where id >= 27
   or name ~* '^[[:space:]]*player[[:space:]]*(2[6-9]|30)[[:space:]]*$';

delete from players where team_id in (14, 15);
delete from teams where id in (14, 15);

-- --- force 5 / 4 / 4 --------------------------------------------------------
-- Relax checks while we reshuffle; pool_pos must stay 1–5 afterward.
alter table teams drop constraint if exists teams_pool_pos_check;
alter table teams drop constraint if exists teams_pool_pool_pos_key;

update teams set pool = 'A', pool_pos = id where id between 1 and 13;

update teams set pool = 'A', pool_pos = 1 where id = 1;
update teams set pool = 'A', pool_pos = 2 where id = 2;
update teams set pool = 'A', pool_pos = 3 where id = 3;
update teams set pool = 'A', pool_pos = 4 where id = 4;
update teams set pool = 'A', pool_pos = 5 where id = 5;
update teams set pool = 'B', pool_pos = 1 where id = 6;
update teams set pool = 'B', pool_pos = 2 where id = 7;
update teams set pool = 'B', pool_pos = 3 where id = 8;
update teams set pool = 'B', pool_pos = 4 where id = 9;
update teams set pool = 'C', pool_pos = 1 where id = 10;
update teams set pool = 'C', pool_pos = 2 where id = 11;
update teams set pool = 'C', pool_pos = 3 where id = 12;
update teams set pool = 'C', pool_pos = 4 where id = 13;

alter table teams add constraint teams_pool_pos_check check (pool_pos between 1 and 5);
alter table teams add constraint teams_pool_pool_pos_key unique (pool, pool_pos);

update teams set name = 'Team ' || id where id between 1 and 13;

-- --- exactly two players per team ------------------------------------------
-- Keep the first two seats on each team (by slot, then id). Park every other
-- player on team 1 temporarily, then fill any short team from that pool.
with ranked as (
  select
    id,
    team_id,
    row_number() over (partition by team_id order by slot, id) as seat_rank
  from players
  where team_id between 1 and 13
)
update players p
set team_id = 1,
    slot = 90 + ranked.seat_rank,
    updated_at = now()
from ranked
where p.id = ranked.id
  and ranked.seat_rank > 2;

-- Assign open slots 1..2 on each team from parked extras (and any still short).
with
needs as (
  select t.id as team_id, s.slot
  from teams t
  cross join (values (1), (2)) as s(slot)
  where t.id between 1 and 13
    and not exists (
      select 1 from players p where p.team_id = t.id and p.slot = s.slot
    )
  order by t.id, s.slot
),
extras as (
  select id, row_number() over (order by slot, id) as n
  from players
  where team_id = 1 and slot > 2
),
need_rows as (
  select team_id, slot, row_number() over (order by team_id, slot) as n
  from needs
)
update players p
set team_id = need_rows.team_id,
    slot = need_rows.slot,
    updated_at = now()
from extras
join need_rows on need_rows.n = extras.n
where p.id = extras.id;

-- Normalize slots on every team to 1 and 2 in stable order.
with ordered as (
  select
    id,
    row_number() over (partition by team_id order by slot, id) as seat
  from players
  where team_id between 1 and 13
)
update players p
set slot = ordered.seat,
    updated_at = now()
from ordered
where p.id = ordered.id
  and ordered.seat <= 2;

-- Drop any player still beyond two seats (should be none if count was 26).
delete from players
where id in (
  select id from (
    select
      id,
      row_number() over (partition by team_id order by slot, id) as seat
    from players
    where team_id between 1 and 13
  ) x
  where seat > 2
);

-- Fill any still-empty seats with placeholder players so pairing always shows 2 slots.
insert into players (team_id, slot, name, nickname, bio, stats, edit_token)
select
  t.id,
  s.slot,
  'Player',
  '',
  '',
  '[]'::jsonb,
  replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '')
from teams t
cross join (values (1), (2)) as s(slot)
where t.id between 1 and 13
  and not exists (
    select 1 from players p where p.team_id = t.id and p.slot = s.slot
  );

-- --- rebuild group play -----------------------------------------------------
delete from matches where phase = 'pool';

insert into matches (code, phase, pool, label, round, court, start_min, team_a, team_b) values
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

  ('B-R1', 'pool', 'B', 'Green group, Round 1', 1, 2, 10, 6, 7),
  ('B-R2', 'pool', 'B', 'Green group, Round 2', 2, 2, 20, 8, 9),
  ('B-R3', 'pool', 'B', 'Green group, Round 3', 3, 2, 30, 6, 8),
  ('B-R4', 'pool', 'B', 'Green group, Round 4', 4, 2, 40, 7, 9),
  ('B-R5', 'pool', 'B', 'Green group, Round 5', 5, 2, 50, 6, 9),
  ('B-R6', 'pool', 'B', 'Green group, Round 6', 6, 2, 60, 7, 8),

  ('C-R1', 'pool', 'C', 'Blue group, Round 1', 1, 3, 10, 10, 11),
  ('C-R2', 'pool', 'C', 'Blue group, Round 2', 2, 3, 20, 12, 13),
  ('C-R3', 'pool', 'C', 'Blue group, Round 3', 3, 3, 30, 10, 12),
  ('C-R4', 'pool', 'C', 'Blue group, Round 4', 4, 3, 40, 11, 13),
  ('C-R5', 'pool', 'C', 'Blue group, Round 5', 5, 3, 50, 10, 13),
  ('C-R6', 'pool', 'C', 'Blue group, Round 6', 6, 3, 60, 11, 12),

  ('X-R7A', 'pool', null, 'Crossover, Round 7', 7, 2, 70, 6, 10),
  ('X-R7B', 'pool', null, 'Crossover, Round 7', 7, 3, 70, 9, 13),
  ('X-R8A', 'pool', null, 'Crossover, Round 8', 8, 2, 80, 7, 11),
  ('X-R8B', 'pool', null, 'Crossover, Round 8', 8, 3, 80, 8, 12);

update teams set seed = null;

update settings set version = version + 1, updated_at = now() where id = 1;
