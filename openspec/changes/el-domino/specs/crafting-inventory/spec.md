## ADDED Requirements

### Requirement: Dealing the dominoes
The dominoes (`dominoes`, an oddity of weight 1, never spent, never rolled as loot) SHALL have one use, *Jugar* (action `DEAL`, 2 s), whose conditions are the night phase and a lit fire within 2 tiles of the user. When it completes on the host it asks the island's game to seat a table round its user (survival-meters "A night at the dominoes table"), and it spends nothing and applies no other effect: the box stays whole in the user's inventory whatever the answer. A refused *Jugar* use SHALL say why in its own words on the HUD: a failed night condition «El dominó es pa' la noche, al lado de la candela.», a failed fire condition the fire's usual words; any other refusal keeps its usual words. Solo: the same, on the one peer.

#### Scenario: Solo, by day
- **GIVEN** one offline player holding the dominoes at 14:00 by a lit fire
- **WHEN** they try *Jugar*
- **THEN** the use is refused with «El dominó es pa' la noche, al lado de la candela.»

#### Scenario: Solo, at night
- **GIVEN** one offline player holding the dominoes at 22:00 by a lit fire, a companion beside them
- **WHEN** they use *Jugar*
- **THEN** they sit at the table and the dominoes are still in their inventory, one box
