## MODIFIED Requirements

### Requirement: Speech over names

No name tag SHALL be seen over what somebody else says: while a speech bubble covers any of a teammate's name, or of the health strip under it, that one SHALL not be drawn, and it SHALL come back as soon as the bubble goes or moves off it. The speaker's own name stands under their own bubble. A solo player has no name tags on screen.

#### Scenario: Two shoulder to shoulder on a raft

- **GIVEN** a player who speaks beside a hurt teammate whose name tag shows
- **WHEN** the bubble and the tag overlap on screen
- **THEN** every word of the bubble is read, and the name is back when the bubble goes

#### Scenario: One player offline

- **GIVEN** a run with exactly 1 player
- **WHEN** they speak
- **THEN** no name tag shows, and the bubble is drawn as it always was
