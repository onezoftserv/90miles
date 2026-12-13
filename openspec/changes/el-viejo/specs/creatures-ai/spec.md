## ADDED Requirements

### Requirement: The old crocodile guards its nest
El Viejo SHALL spawn once a run on the mangrove chain beside the stranded skiff, on water within 6 tiles of it. While it guards, a player within its attack range SHALL make it rise; after its tell it SHALL deal its damage and bleeding to that player if they are still in reach, then sink for its retreat time. Six hits landed while it is up SHALL drive it off the nest for a while, after which it returns. Once each dusk it SHALL leave the nest to hunt for 90 s, harming nobody there, then return. Five cooked crabs handed to it SHALL put it to sleep for a full night. The numbers SHALL be the same for any party size, and every rule SHALL be reachable by one player, offline.

#### Scenario: Stepping back from the tell, solo
- **GIVEN** one offline player who walks within reach of the nest
- **WHEN** they step out of reach before the tell ends
- **THEN** the lunge misses and they lose no health

#### Scenario: The dusk window
- **GIVEN** El Viejo guarding its nest
- **WHEN** dusk begins
- **THEN** it leaves for 90 s, a player at the nest is not attacked, and it returns to guard

#### Scenario: Five crabs
- **GIVEN** a player with five cooked crabs beside it
- **WHEN** they hand it the fifth
- **THEN** it sleeps for a full night and rises at nobody

#### Scenario: Six hits
- **GIVEN** El Viejo risen at a player
- **WHEN** six hits land while it is up
- **THEN** it is driven off the nest, not killed, and later returns
