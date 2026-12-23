## MODIFIED Requirements

### Requirement: The launch's strength warning
The launch prompt of a built raft or of a carrier ready to ride SHALL add the line "Flojo: si caes, nadas poco." ("Weak: fall in, you won't last.") while the player reading it has less than 30 energy: a fall into the sea costs 10, and under 20 a swimmer is the sharks' first choice. Each peer reads its own player. The line never refuses the launch. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, straight from the build
- **GIVEN** one offline player with 12 energy beside their built raft
- **WHEN** the prompt is drawn
- **THEN** its lines include "Flojo: si caes, nadas poco."; with 30 energy it does not
