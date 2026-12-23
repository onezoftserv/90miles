## ADDED Requirements

### Requirement: What the raft ran into
A crossing on a shared vessel SHALL keep how many times something struck it and what the last one was: a rock (`piedra`), a waterspout (`tromba`), drifting wood or a drum (`palo`), a shark, the tiger among them (`tiburon`), or a sperm whale (`cachalote`). Nothing else counts, whatever it takes from the vessel: not a swell or the squall's blow, for nobody runs into the wind, nor a sail that tears, a sargassum mat, a leak or the wear of the landing. The two SHALL stay in the host's copy of the crossing's result, are kept with the rest of it in a run that is put down, and may be missing from an older one, which then says nothing of it. No client is sent them. On a crossing where each has their own board nothing is kept. With exactly 1 player, offline, the same.

#### Scenario: Solo, two rocks and a log
- **GIVEN** one offline player whose raft is hit by two rocks and then by a drifting log
- **WHEN** they land
- **THEN** the result says 3, the last one `palo`

#### Scenario: Solo, the squall takes the sail
- **GIVEN** one offline player whose raft hit one rock, and who still had the sail set when the squall landed
- **WHEN** they land with nothing else after
- **THEN** the result says 1, the last one `piedra`

#### Scenario: The answer stays with the host
- **GIVEN** a host and a client who landed on a raft that was hit twice
- **WHEN** the client's copy of the result is read
- **THEN** it says nothing of what the raft ran into
