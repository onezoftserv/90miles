## ADDED Requirements

### Requirement: El álbum
The game SHALL keep, per machine and across runs, the creature kinds its players have seen, noted and killed, and SHALL use it to say each kind's sight line once ever and to make a known kind quicker to note.

#### Scenario: First sight
- **WHEN** the local player first comes within 7 tiles of a creature kind never seen on this machine
- **THEN** that player says the kind's sight line in a bubble held 1.5 s plus 1 s per 15 characters, and the kind is kept as seen

#### Scenario: Seen before
- **WHEN** a kind already in the album comes into sight in a later run
- **THEN** no line is said

#### Scenario: A known note
- **WHEN** a kind noted in an earlier run is watched unseen
- **THEN** its apunte is written in half the watch time

#### Scenario: Run end
- **WHEN** a run ends
- **THEN** its kills are kept in the album and the summary screen shows how many kinds have been seen out of all kinds that have a line

#### Scenario: Solo
- **WHEN** one player plays offline
- **THEN** the album fills, lines are said and the count shows exactly as with more players
