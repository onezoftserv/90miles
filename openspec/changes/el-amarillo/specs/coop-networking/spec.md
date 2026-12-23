## ADDED Requirements

### Requirement: The small print on every peer
Whether a run's forks have small print, and which, SHALL be worked out by each peer from the run's number, the stop and the offers it already has, and never be sent. What a print does to a crossing SHALL be the host's alone: clients receive the plan, as always, and the crossing's result carries which print it had. A client's word about any of it changes nothing. A joiner reads the same arrow and the same man as everybody, from the moment it knows the run's number. A party that leaves in two crossings pays on each what the heading they both follow says. What El amarillo remembers of each player (on which island they last talked, what he has already said of a loss or a capture) SHALL be kept by the host for the player and not for the connection, and given back to friends in a run gone on with. With exactly 1 player offline nothing is sent.

#### Scenario: A client reads the same arrow
- **GIVEN** a host in Spanish and a client in English on an island whose fork has small print
- **WHEN** both look at the post, and the client turns it
- **THEN** both prompts have the same print, each in its own language, and both rows tell the turn with the new one

#### Scenario: Somebody joins on island 3
- **GIVEN** a run dealt small print, on island 3
- **WHEN** a client joins
- **THEN** it sees the man, the paper on the post and the same two prints

#### Scenario: Two rafts
- **GIVEN** a party of four on island 4 whose heading has `lancha`, two of whom launch the raft and two later a boat
- **WHEN** both crossings are rolled
- **THEN** each has its cutter and its clean water

#### Scenario: Solo sends nothing
- **GIVEN** exactly one offline player who crosses by a heading with a print
- **WHEN** the crossing ends
- **THEN** everything applied and nothing was sent to anyone
