# Spec Delta

## MODIFIED Requirements

### Requirement: Land crab night theft
Land crabs SHALL spawn at night, 6 per beach (4-connected, 8+ beach cells) times the party scaling, and leave at dawn. Each takes 1 food item per minute from the nearest food pick-up on the ground. A crab never enters within 5 tiles of a lit fire. A fire lit at night start halves the crabs spawned and one lit later sends half the living crabs away (rounded down). A crab pinches a player who stays next to it for 5 damage, once a second, at most `thief_bites` (3) times in its life (one night); after the last pinch it runs off for 10 s and from then on it ignores players. A beach's 6 crabs can therefore take at most 90 health: a full-health player who never moves is not killed by land crabs alone. A crab never pinches a player a patrol squad holds (a captive led to the dinghy, sitting in it or aboard the boat) or took. A lone player guards a stash alone with one fire.

#### Scenario: Solo night on the sandbar
- GIVEN a 1-player sandbar at dusk with no fire
- WHEN night begins
- THEN 6 land crabs stand on beach cells; none existed during the day, and none is left after dawn begins

#### Scenario: Solo fire halves the crabs
- GIVEN a 1-player sandbar at dusk with one lit fire
- WHEN night begins
- THEN 3 land crabs spawn, and none stands within 5 tiles of the fire

#### Scenario: Party scaling
- GIVEN a sandbar at dusk with 1, 2, 3 and 4 players in turn
- WHEN night begins
- THEN 6, 7, 8 and 10 land crabs spawn

#### Scenario: Crab steals from a stash
- GIVEN a 1-player night with a pick-up of 3 coconuts on the beach and one crab beside it, no fire
- WHEN 60 s pass
- THEN the pick-up holds 2 coconuts and the crab is fleeing with 1

#### Scenario: A stash by the fire is safe
- GIVEN the same pick-up 3 tiles from a lit fire
- WHEN 120 s of night pass
- THEN the pick-up still holds 3 coconuts

#### Scenario: Solo player who never moves is pinched three times
- **GIVEN** a 1-player night with a full-health player standing still beside one land crab
- **WHEN** 120 s pass
- **THEN** the player is at 85 health, the crab ran off after its third pinch and is not pinching

#### Scenario: Solo player among a beach's six crabs lives
- **GIVEN** a 1-player night with a full-health player standing still among 6 land crabs
- **WHEN** 300 s pass
- **THEN** the player is alive with at least 10 health

#### Scenario: Solo captive is left alone
- **GIVEN** a 1-player night with the player a squad's captive, beside one land crab
- **WHEN** 30 s pass
- **THEN** the player is at 100 health and the crab never pinched

## ADDED Requirements

### Requirement: Held players are not a crab's prey
A land crab and a raid crab SHALL never go for, bite or rob a player who is out of play in a squad's hands: a captive (led, seated in the dinghy or aboard the boat) or a taken player. Such a player is not counted when a raider looks for its quarry or for the nearest player; the patrol, the gulls and the sharks keep their own rules. With exactly 1 player, a captive whose capture scene is still running loses no health and no food to crabs.

#### Scenario: Solo captive in a raid
- **GIVEN** a 1-player raid, the player a captive carrying 2 coconuts, one released raider 4 tiles away
- **WHEN** 60 s pass
- **THEN** the player is at 100 health with 2 coconuts and the raider never bit

#### Scenario: A free teammate is still prey
- **GIVEN** a 2-player raid with one captive and one free player carrying food
- **WHEN** the wave is released
- **THEN** the raiders dealt to the captive go for the free player
