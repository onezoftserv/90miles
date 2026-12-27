## MODIFIED Requirements

### Requirement: Land crab night theft
Land crabs SHALL spawn at night, 6 per beach (4-connected, 8+ beach cells) times the party scaling, and leave at dawn. Each takes 1 food item per minute from the nearest food pick-up on the ground. A crab never enters within 5 tiles of a lit fire, nor within the crab radius of a lit light (a chismosa, a torch or a burning flare, in hand or set down, or a fitting's, such as the resort's generator, while "Raid crabs and lamp light" holds): one caught inside leaves, one chasing a player inside gives up, and food lying within the radius plus 1.5 tiles is not taken. A fire lit at night start halves the crabs spawned and one lit later sends half the living crabs away (rounded down). A crab pinches a player who stays next to it for 5 damage, once a second, at most `thief_bites` (3) times in its life (one night); after the last pinch it runs off for 10 s and from then on it ignores players. They take turns: no more than a pack (the crab that pinched and the `pack_call_max` its pinch calls: 3) pinch the same player at a time, and one that finds no place goes on with its food, unless a pinch has called it: then it keeps after that player until a place is free or it gives the chase up. However many beaches they came out on, all the land crabs of an island together pinch one player at most `thief_bites_per_player` (18) times in a night, a beach's 6 crabs × 3, and from then on leave that player alone; a crab that is killed, caught or sent off takes nothing out of that count, and it starts again at dawn. Land crabs can therefore take at most 90 health a night: a full-health player who never moves is not killed by land crabs alone. A crab never pinches a player a patrol squad holds (a captive led to the dinghy, sitting in it or aboard the boat) or took. The ship's rats, which run the same machine and take the same turns, mind a fire and no lamp. A lone player guards a stash alone with one fire or one lit lamp.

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

#### Scenario: Solo, a stash by a lamp
- **GIVEN** a 1-player night with 3 coconuts lying beside a lit chismosa, the player standing by it, and a land crab 8 tiles off
- **WHEN** 90 s pass
- **THEN** the crab was never closer to the lamp than 3 tiles, the coconuts are all there and the player was not pinched

#### Scenario: Solo, food out of the lamp's reach
- **GIVEN** the same crab with coconuts by the lamp and others 12 tiles from it
- **WHEN** 90 s pass
- **THEN** it took of the ones in the dark

#### Scenario: Solo, more than one beach
- **GIVEN** a 1-player night with a full-health player standing still among 12 land crabs, the crabs of two beaches
- **WHEN** 300 s pass
- **THEN** the player is at 10 health, as among six

#### Scenario: Solo, they take turns
- **GIVEN** a 1-player night with a player standing still among 12 land crabs, and food on the sand seven tiles off
- **WHEN** half a second passes
- **THEN** 3 of them are pinching the player and the other 9 are on their way to the food; after two and a half seconds the player has lost 30 health at most

#### Scenario: Two on the same beach
- **GIVEN** a full-health player standing still among 12 land crabs and another among 12 more
- **WHEN** 300 s pass
- **THEN** both were pinched and each has at least 10 health

#### Scenario: Solo, one that pinched is killed
- GIVEN 1 player whom 12 land crabs have pinched 18 times, with 10 health left
- WHEN every crab that pinched is killed and the others stay beside the player
- THEN the player still has 10 health a minute later
