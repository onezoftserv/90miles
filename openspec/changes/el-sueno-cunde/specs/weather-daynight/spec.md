## MODIFIED Requirements

### Requirement: The night goes faster while the party sleeps
While every living player on the island is asleep (dead players, players who left by a route and taken captives are not counted; a downed, captive or disconnected player is counted and is not asleep; a player at the dominoes table counts as asleep, survival-meters "A night at the dominoes table"), the host SHALL run its simulation `sleep_rate` (20) times faster, or `table_rate` (6) while anyone is at the dominoes table, whose eyes are open, and at the ordinary pace at every other time. The whole night (300 s) goes by in 15 s of the player's time. While anyone of the run is out on a crossing the pace SHALL be the ordinary one, whoever sleeps: they steer with their own hands. A player asleep in a bed is asleep at any hour (survival-meters "A day in the family's bed"), so a party that all sleeps, some in a bed and the rest the night's sleep, or all in a bed in daylight, goes faster too. A player in a siesta or waiting for the dark (survival-meters "Waiting for the dark") counts as asleep too, so a party that all rests by day lets the day go by at the same pace. The faster pace is one switch on the host's time, so the clock, the weather cycle and its warnings, the raid's delay, warning and length, the patrols' laps, the fires' burn and the meters all advance through the same seconds they would have taken awake, in steps of the world no longer than `longest_step_s` (0.1 s): the host takes more steps a second instead of longer ones, and the usual number again when the pace returns. No time of day is set, no phase is skipped and no schedule is moved. The pace returns to ordinary the moment any counted player is not asleep, and when the island is left. Clients are not sped up: they follow the host's state, and the host sends the sky when the pace returns to ordinary. What waits on a person or a line on the host keeps real seconds meanwhile (coop-networking "Rest on every peer"). A party of one is everyone: a lone sleeping player's night goes faster, and so does a lone player's day in a bed (720 s of the clock in 36 s).

#### Scenario: Solo
- **GIVEN** one offline player asleep by a fire at night
- **WHEN** the host next steps
- **THEN** the pace is 20; when they get up it is 1

#### Scenario: Solo, no longer steps
- **GIVEN** one offline player asleep, the pace 20
- **WHEN** the host steps the world
- **THEN** no step is longer than 0.1 s of the clock, and once they are up the world takes its usual 60 steps a second

#### Scenario: A friend at sea
- **GIVEN** two players, one alone on the raft in a crossing and the other asleep by a fire
- **WHEN** the host steps
- **THEN** the pace is 1 until the crossing ends, and then 20

#### Scenario: The one clock
- **GIVEN** the pace at 20 on the host
- **WHEN** 30 frames pass
- **THEN** the game's one clock has run more than three times the wall time, by its own advance

#### Scenario: One awake
- **GIVEN** a host and a client at night by a fire, the client's player asleep and the host's awake
- **WHEN** time passes
- **THEN** the pace stays 1; when the host's player sleeps too it becomes 20

#### Scenario: Solo in the bed at noon
- **GIVEN** one offline player asleep in the family's bed at noon
- **WHEN** the host next steps
- **THEN** the pace is 20, and it is 1 again when they get up

#### Scenario: Solo at the table
- **GIVEN** one offline player at the dominoes table with a companion at night
- **WHEN** the host next steps
- **THEN** the pace is 6; when the game breaks up it is 1

#### Scenario: One plays, one sleeps
- **GIVEN** a host and a client at night, the host's player at the dominoes table with a companion and the client's player asleep by the fire
- **WHEN** the host next steps
- **THEN** the pace is 6

#### Scenario: One waits, one works
- **GIVEN** a host and a client by day with the raft ready, the client's player waiting for the dark and the host's on their feet
- **WHEN** time passes
- **THEN** the pace stays 1; when the host's player waits too it becomes 20
