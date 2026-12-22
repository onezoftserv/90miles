## MODIFIED Requirements

### Requirement: The night goes faster while the party sleeps
While every living player on the island is asleep (dead players, players who left by a route and taken captives are not counted; a downed, captive or disconnected player is counted and is not asleep; a player at the dominoes table counts as asleep, survival-meters "A night at the dominoes table"), the host SHALL run its simulation `sleep_rate` (6) times faster, and at the ordinary pace at every other time. A player asleep in a bed is asleep at any hour (survival-meters "A day in the family's bed"), so a party that all sleeps, some in a bed and the rest the night's sleep, or all in a bed in daylight, goes faster too. A player in a siesta or waiting for the dark (survival-meters "Waiting for the dark") counts as asleep too, so a party that all rests by day lets the day go by at the same pace. The faster pace is one switch on the host's time, so the clock, the weather cycle and its warnings, the raid's delay, warning and length, the patrols' laps, the fires' burn and the meters all advance through the same seconds they would have taken awake, in the same fixed steps: no time of day is set, no phase is skipped and no schedule is moved. The pace returns to ordinary the moment any counted player is not asleep, and when the island is left. Clients are not sped up: they follow the host's state, and the host sends the sky when the pace returns to ordinary. A party of one is everyone: a lone sleeping player's night goes faster, and so does a lone player's day in a bed (720 s of the clock in 120 s).

#### Scenario: Solo
- **GIVEN** one offline player asleep by a fire at night
- **WHEN** the host next steps
- **THEN** the pace is 6; when they get up it is 1

#### Scenario: The one clock
- **GIVEN** the pace at 6 on the host
- **WHEN** 30 frames pass
- **THEN** the game's one clock has run more than three times the wall time, by its own advance

#### Scenario: One awake
- **GIVEN** a host and a client at night by a fire, the client's player asleep and the host's awake
- **WHEN** time passes
- **THEN** the pace stays 1; when the host's player sleeps too it becomes 6

#### Scenario: Solo in the bed at noon
- **GIVEN** one offline player asleep in the family's bed at noon
- **WHEN** the host next steps
- **THEN** the pace is 6, and it is 1 again when they get up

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
- **THEN** the pace stays 1; when the host's player waits too it becomes 6
