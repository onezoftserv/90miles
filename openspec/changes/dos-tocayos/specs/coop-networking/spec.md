## ADDED Requirements

### Requirement: Names aboard are told apart
When a joining player's cleaned name is one somebody aboard already has, the host SHALL give them that name with the first number from 2 up that nobody aboard has, within the 16 characters (the name's end is cut to fit). The player who already had the name keeps it. A player who takes their own body back keeps the name they had. The name in the player's settings does not change. Solo has one player, whose name is never numbered.

#### Scenario: Two who kept the name offered
- **GIVEN** a host named Balsero
- **WHEN** a client named Balsero joins
- **THEN** both peers list Balsero and Balsero 2

#### Scenario: Solo
- **WHEN** one player named Balsero starts a solo run, offline
- **THEN** they are Balsero
