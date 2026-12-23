## ADDED Requirements

### Requirement: A refusal is read
A host that refuses a player because the party is full SHALL leave that connection open for `REFUSED_LEAVES_S` (2 seconds) so that the player reads why and hangs up, and SHALL close it afterwards if they have not. Solo: an offline player refuses nobody.

#### Scenario: A fifth friend whose game reads late
- **GIVEN** a lobby with four players, and a fifth whose game reads the network ten times less often than the host's
- **WHEN** the fifth joins
- **THEN** their join fails with FULL, not as a dropped connection, and the four stay

#### Scenario: Somebody who does not hang up
- **GIVEN** a refused player whose game stays connected
- **WHEN** 2 seconds pass
- **THEN** the host closes that connection
