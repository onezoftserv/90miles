## ADDED Requirements

### Requirement: The cliff fire calls the fishing boat
A lit fire on a cliff-top cell SHALL be a beacon: the rocky key's cliff fire, in both its looks. While a beacon burns, a player hailing the fishing boat at its hour SHALL meet its fire rule wherever they stand, and the boat SHALL stop whatever its hourly answer (docs/GAME_DESIGN.md §7 "Boat may not stop"; docs/ISLANDS.md §5 "visible for miles"). Without one, "Signal a fishing boat" and "Carriers that may not stop" hold. Solo: one player lights it and hails alone.

#### Scenario: Solo, the beacon calls the boat
- **GIVEN** exactly one offline player on a rocky key at 20:15, beside the fishing boat with no fire within 3 tiles, a lit fire on a cliff-top cell across the island, and an hour whose answer would be a refusal
- **WHEN** they hail the boat
- **THEN** the route starts for them alone and they cross

#### Scenario: A fire on the rock is no beacon
- **GIVEN** the same player with the only lit fire on plain rock across the island
- **WHEN** they hail the boat
- **THEN** nothing starts and the notice row reads "Sin candela al lado no te ven."

#### Scenario: The beacon put out
- **GIVEN** the same player with the beacon put out and a fire beside them, in an hour whose answer is a refusal
- **WHEN** they hail the boat
- **THEN** the boat sails past and the row reads "El barco siguió de largo."

#### Scenario: Every hailer at once
- **GIVEN** two players beside the boat at 20:15 and a beacon burning, neither with a fire beside them
- **WHEN** one of them hails it
- **THEN** the route starts and takes both
