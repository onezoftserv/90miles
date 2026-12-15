## ADDED Requirements

### Requirement: Sting and poison time on every peer
The host SHALL keep each player's sting time left, poison time left, and the time the latest dose of poison left when it started, in plain meter properties synced like the other meters, each set to 0 when its status ends. Clients only read them. A late joiner gets them with the rest of the player's state. With exactly 1 player, offline, the properties are the host's own and nothing is sent.

#### Scenario: A client reads the poison time
- **GIVEN** a host and a client, the client's player poisoned on the host by a 40 s dose 20 s ago
- **WHEN** the client's game reads its own player's poison time and its length
- **THEN** it reads 20 s of 40 s, to within one sync interval

#### Scenario: Solo poison until cured
- **GIVEN** a 1-player run, offline, whose player is poisoned with no time given
- **WHEN** the game reads the poison time
- **THEN** it reads 0, and the poison lasts until cured
