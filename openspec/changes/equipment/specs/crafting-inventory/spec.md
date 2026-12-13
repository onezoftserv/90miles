# Spec Delta

## ADDED Requirements

### Requirement: Gear works while worn
An item with an equip slot SHALL have one use, Ponerse, that spends nothing and takes the item's donning time (`time_s`). It puts the item on; on a worn item the same use takes it off. A worn item stays in its inventory slot. A body wears at most one item per equip slot: putting one on takes off the item worn in that place (fins and sandals share the feet). A stack that leaves its slot is no longer worn. An item with an equip slot SHALL give its modifiers and capabilities only while worn; an item with no equip slot gives them while carried; each item id counts once. The host owns the worn flags and sends them with the inventory; a client accepts the flag only on an item with an equip slot. Solo alternative: none needed; a player wears their own items.

#### Scenario: Solo puts the hat on and takes it off
- **GIVEN** 1 player, offline, with a yarey hat in the inventory
- **WHEN** they use it
- **THEN** the hat is worn and still in its slot, and using it again takes it off

#### Scenario: Fins push the sandals off
- **GIVEN** a player wearing sandals, with fins in the inventory
- **WHEN** they put the fins on
- **THEN** the fins are worn and the sandals are not

#### Scenario: Gloves in the bag protect nothing
- **GIVEN** a player carrying gloves that are not worn
- **WHEN** something asks whether the player has hand protection
- **THEN** the answer is no, and yes once the gloves are worn

#### Scenario: Two pliers count once
- **GIVEN** a player carrying two pliers
- **WHEN** their build speed is read
- **THEN** it is ×1.5, not ×2.25

### Requirement: What gear changes
The run SHALL read the holder-scoped modifiers of the items in effect on a player: heat gain multiplies the heat the player takes (anywhere for ALWAYS, on land for ON_LAND); walk speed multiplies movement on land and swim speed in the water, on the host and in the client's prediction alike; a SET swim thirst replaces the tuning's swim factor while swimming (the lowest wins); build speed multiplies the work factor with the background and a song. A worn life vest (FLOAT_AT_ZERO_ENERGY) keeps a rider with no energy from drowning at sea. Solo alternative: none needed; every reader reads the player's own body.

#### Scenario: Solo under a hat in the sun
- **GIVEN** 1 player, offline, on land at midday wearing the yarey hat
- **WHEN** their meter context is built
- **THEN** its heat factor is 0.7 of what it is with the hat in the bag

#### Scenario: Fins in the water and on land
- **GIVEN** a player wearing fins
- **WHEN** they move on land, then in the water
- **THEN** they walk at 0.7 of their speed and swim at 1.3

#### Scenario: The wetsuit's swim thirst
- **GIVEN** a player wearing the wetsuit while swimming
- **WHEN** their thirst drains
- **THEN** it drains at twice the resting rate instead of the tuning's three times

#### Scenario: Pliers at the bench
- **GIVEN** a player with no background who carries pliers
- **WHEN** they work a bench recipe
- **THEN** the work goes 1.5 times as fast

### Requirement: A squall takes a worn hat
When a weather falls, the host SHALL remove from each player every worn item whose `drops_in_weather_ids` names it; the same item carried and not worn stays. The yarey hat is the only one today (squall); the red-band hat never comes off. Solo alternative: none needed.

#### Scenario: Solo loses the worn hat and keeps the spare
- **GIVEN** 1 player, offline, wearing one yarey hat with a second in the bag
- **WHEN** a squall falls
- **THEN** the worn hat is gone and the one in the bag stays

#### Scenario: Taken off in time
- **GIVEN** a player wearing the yarey hat when a squall is warned
- **WHEN** they take it off before the squall falls
- **THEN** they still have the hat after the squall

### Requirement: The gear's sources
Ramón SHALL sell one yarey hat (value 3), Mirta one wetsuit (value 5) and Tito one life vest (value 6); the fins lie in the tide cave. Mirta's nylon spool SHALL have a use, Armar: with a piece of driftwood in the bag it takes the driftwood and one spool and gives a fishing line, after 5 s; with no driftwood it is refused. Solo alternative: none needed; traders sell to one player.

#### Scenario: Solo rigs a hand line on the reef
- **GIVEN** 1 player, offline, with two spools and a piece of driftwood
- **WHEN** they use a spool
- **THEN** they hold a fishing line, one spool and no driftwood
