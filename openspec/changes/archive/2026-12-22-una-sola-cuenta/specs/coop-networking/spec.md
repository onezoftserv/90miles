## ADDED Requirements

### Requirement: One run length for everybody

The host SHALL send the seconds the run has lasted with the world state a joiner gets and with every sky resync, and a client SHALL count its run from there, so every summary shows the run's length and not the time that player was in it. With one player the length is their own clock's.

#### Scenario: A late joiner's summary

- **GIVEN** a run 100 s old on the host
- **WHEN** a player joins and the run ends
- **THEN** both summaries show the same length, within a second

### Requirement: Speech over names

A speech bubble SHALL be drawn over every name tag, so a teammate standing against the speaker never covers a word. A solo player has no name tags on screen.

#### Scenario: Two shoulder to shoulder on a raft

- **GIVEN** a player who speaks beside a hurt teammate whose name tag shows
- **WHEN** the bubble and the tag overlap on screen
- **THEN** the bubble is drawn over the tag
