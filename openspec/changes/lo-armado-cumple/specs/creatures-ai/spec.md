## MODIFIED Requirements

### Requirement: Land crab night theft
Land crabs SHALL spawn at night, 6 per beach (4-connected, 8+ beach cells) times the party scaling, and leave at dawn. Each takes 1 food item per minute from the nearest food pick-up on the ground. A crab never enters within 5 tiles of a lit fire, nor within the crab radius of a lit light (a chismosa, a torch or a burning flare, in hand or set down, or a fitting's, such as the resort's generator, while "Raid crabs and lamp light" holds): one caught inside leaves, one chasing a player inside gives up, and food lying within the radius plus 1.5 tiles is not taken. A fire lit at night start halves the crabs spawned and one lit later sends half the living crabs away (rounded down). A crab pinches a player who stays next to it for 5 damage, once a second, at most `thief_bites` (3) times in its life (one night); after the last pinch it runs off for 10 s and from then on it ignores players. A beach's 6 crabs can therefore take at most 90 health: a full-health player who never moves is not killed by land crabs alone. A crab never pinches a player a patrol squad holds (a captive led to the dinghy, sitting in it or aboard the boat) or took. The ship's rats, which run the same machine, mind a fire and no lamp. A lone player guards a stash alone with one fire or one lit lamp.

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

### Requirement: Drift trap
A drift-trap creature SHALL drift through water only, within its leash of where it spawned, sting a player in the water who touches it, then rest for its retreat time; a strike it outlives SHALL push it away, and a bare-handed strike SHALL sting the striker whether it lives or that blow kills it. An item in hand that is no weapon (a stick of driftwood) counts as a bare hand; a weapon whose last use breaks in the blow does not.

#### Scenario: A touch in the water
- **WHEN** a player standing in the shallows comes within 0.6 tiles of a man o' war
- **THEN** the player takes its damage and is stung, and it rests 6 s without stinging again

#### Scenario: From the sand
- **WHEN** a player stands on the beach beside it
- **THEN** it does not sting

#### Scenario: A bare hand
- **WHEN** a player with nothing in hand strikes it
- **THEN** the striker takes its damage and is stung, and it is dead (2 health) or, were it to live, pushed away

#### Scenario: Solo
- **WHEN** one player offline lands on reef island 3 of run seed 1
- **THEN** men o' war drift in its shallows

#### Scenario: Solo, a blade
- **GIVEN** one offline player with a knife or a spear in hand beside a man o' war
- **WHEN** they strike it
- **THEN** it dies and nobody is stung
