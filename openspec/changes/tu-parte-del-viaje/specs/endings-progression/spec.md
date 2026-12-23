## ADDED Requirements

### Requirement: A guest's own part of a run
A client's profile SHALL keep that player's own part of the run they are in: the libreta, the apuntes, and what was counted toward the profile (crossings, islands, people met, getting up, captures), under the run's seed. It SHALL be written as each island is reached and when the client leaves the run or loses it, and put back once when the client is in a run with that seed again, whether after a dropped connection or in a run the host left for another day. The island they come back to SHALL count once. A client who comes back to their own body SHALL carry what it learned like the others at the run's end. The end of the run SHALL clear it. A lobby, a run with another seed, a solo run and a run this install hosts SHALL neither use nor change it. Nothing of it is sent to anybody.

#### Scenario: A connection that drops
- **GIVEN** a host and two guests who each crossed twice by raft and practised building
- **WHEN** one guest's connection drops, they come back within the 90 s and the run ends
- **THEN** both guests' profiles carry the same skills and the same counts, and the run is counted once

#### Scenario: A line that comes back, all the way to the landing
- **GIVEN** two guests who met the same person, heard the same lines and were taught the same recipe
- **WHEN** one of them loses the host, sees the lost-connection screen, comes back without closing the game, and the party lands
- **THEN** both summaries show the same prizes, the first landing with their oficio among them, and both profiles keep the same skills, recipes, people, lines heard, landings and best mile

#### Scenario: Another day
- **GIVEN** a co-op run on island 2 that its host left for later
- **WHEN** the host goes on with it and the guest comes in from the lobby
- **THEN** the guest's libreta has its pages and their counts are as they left them

#### Scenario: Another run
- **GIVEN** a guest whose profile keeps their part of one run
- **WHEN** they join a run with another seed
- **THEN** that run starts with nothing from the first

#### Scenario: Solo
- **GIVEN** exactly one player offline whose profile keeps their part of a friend's run
- **WHEN** they play a run alone, even one with the same seed
- **THEN** it starts with nothing from the friend's, and the friend's part is still kept
