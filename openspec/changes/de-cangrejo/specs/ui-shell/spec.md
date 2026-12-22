## ADDED Requirements

### Requirement: The crab on screen
A dead player who may go on as a crab SHALL read which key does it. As a crab they see it with a camera of its own, read "Cerca de: <name>" and the four keys (carry or drop, warn, joke, stop), and the walk keys walk it. Every peer SHALL draw each crab with its player's name over it and its load on its back, and its jokes in a bubble, each in the reader's language. The living read once for each death that their friend is back as a crab. A solo HUD has none of it.

#### Scenario: Going down
- **GIVEN** a dead player who watches a teammate ashore
- **WHEN** they press attack
- **THEN** a crab with their name appears beside that teammate and their view follows it, and pressing it again gives the teammate's view back

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline
- **WHEN** they play and die
- **THEN** no line, key or crab of this appears
