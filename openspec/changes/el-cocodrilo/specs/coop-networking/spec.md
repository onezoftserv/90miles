## ADDED Requirements

### Requirement: A held player on their own screen
The host SHALL send each player's held state to every peer. While it holds, a client SHALL predict no step of its own player, so the body stays where the host's creature has it, and its interact presses SHALL still reach the host's escape roll. Solo, the one peer is the host and the rule changes nothing.

#### Scenario: A client dragged by a crocodile
- **GIVEN** a host and a client, a crocodile holding the client's player
- **WHEN** the client holds a direction key
- **THEN** its own screen shows its player where the host drags them, and its mash frees them on the host and then on its screen
