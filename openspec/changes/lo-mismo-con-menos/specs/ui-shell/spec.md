## ADDED Requirements

### Requirement: The fade over a screen is found among the fades
Asking which fade is over a part of the screen SHALL go through the fades alone. The answer SHALL be the nearest one that stands beside that part or beside whatever holds it, and none when there is no such fade.

#### Scenario: The shell's fade (1 player)
- **WHEN** a part of the HUD asks in a run played alone
- **THEN** the answer is the shell's fade, and another shell's is never it

#### Scenario: No fade (1 player)
- **WHEN** there is no fade, or the one there was is freed
- **THEN** the answer is none
