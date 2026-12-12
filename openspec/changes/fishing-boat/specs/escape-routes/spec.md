# Spec Delta

## ADDED Requirements

### Requirement: Signal a fishing boat
The `fishing_boat` route SHALL be a SIGHTING route (`game/resources/routes/fishing_boat.tres`): the boat shows off the beach only in the first hour of the night and the last hour before dawn; the player who hails it SHALL have a lit fire within 3 tiles; it takes everyone within 6 tiles of the boat. A hail inside a patrol's lit searchlight cone SHALL be seen and not start, as any launch marked seen. The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; one player lights the fire and hails alone.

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

### Requirement: Carriers that may not stop
A route whose `success_chance` is below 1 SHALL be answered once per in-game hour: the host draws once from a seed of the run seed, the route id and the hour, and a carrier that does not stop is not asked again that hour. A refusal SHALL spend nothing and leave every player on the island.

#### Scenario: One answer an hour
- **GIVEN** a hailed boat that did not stop at 20:15
- **WHEN** it is hailed again at 20:20
- **THEN** it goes past again, whatever its chance, and it can stop at 05:15

#### Scenario: Near its chance
- **GIVEN** the `fishing_boat` route (0.6)
- **WHEN** 400 hours are asked
- **THEN** it stops in 50 to 70 percent of them, and each hour answers the same way twice
