# escape-routes delta

## ADDED Requirements

### Requirement: The horn stops the boat
A route may name an item its carrier hears (`RouteData.hail_item_id`; the fishing boat: the conch horn). A player who meets the route's rules and hails with that item in hand SHALL be answered by a carrier that stops for sure, and the item's own noise SHALL be made once at the hailer, for patrols and creatures too. In the bag it calls nobody, and it replaces neither the fire nor the mirror. One player does it alone.

#### Scenario: Solo, the horn in hand
- **GIVEN** exactly one offline player beside the boat at 20:15 with a lit fire beside them, the conch horn in hand, in an hour whose answer would be a refusal
- **WHEN** they hail it
- **THEN** one noise with the source `conch_horn` is made and the route starts

#### Scenario: Solo, the horn in the bag
- **GIVEN** the same player with something else in hand
- **WHEN** they hail it
- **THEN** the hour's own answer holds

## MODIFIED Requirements

### Requirement: Signal a fishing boat
The `fishing_boat` route SHALL be a SIGHTING route: the boat shows off the beach only in the first hour of the night, the last hour before dawn and the hour of noon (12:00 to 13:00). To hail it a player SHALL have a lit fire within 3 tiles at night, or a mirror under a clear sky at noon; it takes everyone within 6 tiles of the boat. A hail a patrol sees SHALL not start. The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; one player lights the fire or flashes the mirror and hails alone.

#### Scenario: Solo hails the boat to the next island
- **GIVEN** exactly one offline player beside the boat at 20:15 with a lit fire one tile away, on an island whose next island is the coast cay, and a boat that stops
- **WHEN** the player hails it and the crossing runs
- **THEN** the route starts for that player alone, they land on the coast cay, and no boat is beached there

#### Scenario: No fire, no signal
- **GIVEN** exactly one offline player beside the boat at 20:15 with no fire near
- **WHEN** the player hails it
- **THEN** nothing starts and the boat is not asked

#### Scenario: Seen in a patrol's light
- **GIVEN** exactly one offline player with a fire beside the boat at 20:15 and a patrol boat whose lit cone covers them
- **WHEN** the player hails it
- **THEN** the launch is seen and the player stays

#### Scenario: Solo, the mirror at noon
- **GIVEN** exactly one offline player beside the boat at 12:10 under a clear sky, carrying a mirror, and a boat that stops
- **WHEN** they hail it
- **THEN** the route starts for them alone

#### Scenario: Solo, a fire at noon
- **GIVEN** the same player with a lit fire beside them and no mirror
- **WHEN** they hail the boat
- **THEN** nothing starts and the notice row reads "Te falta: espejo."

#### Scenario: Solo, the mirror at night
- **GIVEN** exactly one offline player at 20:15 with a mirror and no fire
- **WHEN** they hail the boat
- **THEN** nothing starts and the notice row reads "Sin candela al lado no te ven."
