## ADDED Requirements

### Requirement: The promise's candle on every peer
When the host accepts a promise, the candle at that island's promise point SHALL be lit on every peer in the run, and on a player who joins or returns while the party is on that island. Offline it is lit for the 1 player with no message.

#### Scenario: Someone promises
- **WHEN** the host's player makes the promise with a client on the island
- **THEN** the candle burns on both screens

#### Scenario: A joiner
- **WHEN** a player joins after the promise was made on this island
- **THEN** the candle burns on their screen
