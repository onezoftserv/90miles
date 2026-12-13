# Spec Delta

## ADDED Requirements

### Requirement: Tania by the observation post
Tania SHALL stand on island 2, the coast cay, when the companion lot picks her (chance 0.35), on the free dry cell nearest the island's hut (the observation post) that a player can walk to from the landing, at most once a run. A spawn rule MAY ask to stand by the hut; an island with no hut SHALL use the landing rule. The first talk SHALL play her greeting and joining lines and she SHALL join the party. Her lines, spawn rule, skills, need and ending roles SHALL be data (`resources/npcs/tania.tres`, `dialogue/tania_*.tres`).

#### Scenario: A lone balsero meets her
- **GIVEN** one offline player on the coast cay in a run whose lot picked her
- **WHEN** they talk to the woman by the post
- **THEN** they hear her greeting and her warning that she will not be captured, and she walks after them

### Requirement: Tania reads the patrol's log
A companion with PREDICT_PATROL_LOOP and no need SHALL show on its badge, on every peer, the seconds until the next patrol boat of its island is in sight ("Lancha en 1:20"), or that it is here ("La lancha 'tá aquí"), read from the boats' synced clock, state and vigilance; with no boat, nothing. A talk with it while a boat patrols SHALL play its `forecast_soon` lines when the boat is 45 s or less away, else its `forecast_later` lines.

#### Scenario: The launch away for half a minute
- **GIVEN** one offline player with Tania and a boat 30 s from its next pass
- **WHEN** the badges refresh
- **THEN** her badge says "Lancha en 0:30" and a talk warns that it comes soon

### Requirement: Found texts at twice the rate
While a living companion with a TEXT_FIND_RATE factor travels with the party, each found page SHALL be laid on its islands times that factor (rounded up; the best factor of the party).

#### Scenario: A second page
- **GIVEN** one offline player with Tania, and the caulking page already laid on one island
- **WHEN** a reef island with the empty raft loads
- **THEN** the page is laid there too

### Requirement: Tania will not be captured
While a patrol's squad rows in or stands ashore on its island, a companion that flees squads SHALL, decided by the host, run into the nearest water (shallows first) and stay there, losing 1 health a second, until a player talks it back; talked back, it SHALL stay out for the rest of that landing. The companion state contract SHALL carry `fled` (a bool; absent means not fled; any other type is no companion), synced to every peer. While fled its badge SHALL say "Se tiró al agua" before any other need but gone, and it SHALL board no route.

#### Scenario: The squad lands
- **GIVEN** one offline player with Tania when a squad rows in
- **WHEN** the host steps
- **THEN** she runs into the water, her health falls, her badge says "Se tiró al agua" and a raft now would leave her

#### Scenario: Fetched
- **GIVEN** Tania in the water while the squad is ashore
- **WHEN** the lone player wades out and talks to her
- **THEN** she comes out and does not run again until the next landing

#### Scenario: The client sees her flee
- **GIVEN** a host and a client, and a squad rowing in on the host
- **WHEN** the host steps
- **THEN** the client's badge shows her in the water without the client deciding it
