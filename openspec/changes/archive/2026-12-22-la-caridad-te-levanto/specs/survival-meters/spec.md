## ADDED Requirements

### Requirement: The medal says it raised you
When a keepsake's free revive stands a player up at zero health, that player's own screen SHALL say on the notice row, with a sound, that the medal raised them and will not again this run. The host tells a client it happened to, and nobody else is told. With exactly 1 player, offline, it SHALL be the same and nothing is sent.

#### Scenario: Solo
- **WHEN** a lone player carrying the Caridad medal would go down
- **THEN** they stand with the revive's health and the notice says the medal raised them and will not again this run

#### Scenario: A client's player
- **WHEN** the medal raises a client's player on the host
- **THEN** that client's screen says it and the host's does not
