## ADDED Requirements

### Requirement: A creature's marks are seen across a room
Whatever is drawn over a creature to warn (the mark of an attack that comes, a crab's claws, the dots of one that waits or is hungry, the strokes of one that rustles, the rings of a bark) and the drops of one that bleeds SHALL be at least 2 pixels of the picture thick, the marks inside a dark outline of their own, whatever the size of the letters. It is the same with exactly 1 player, offline.

#### Scenario: Solo, a bite that comes
- **GIVEN** exactly 1 player, offline, with "Normal" letters, and a creature about to bite
- **WHEN** its mark shows
- **THEN** the mark's bar is 2 pixels wide inside its outline

#### Scenario: Solo, a wounded one
- **GIVEN** exactly 1 player, offline, and a creature that bleeds
- **WHEN** a drop falls from it
- **THEN** the drop is 2 pixels wide
