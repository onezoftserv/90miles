## ADDED Requirements

### Requirement: A weapon's card says its hit
The item card of a weapon SHALL have a row with the damage of one hit and of one hit on a creature that has not noticed anyone, both as the fight counts them for the player holding the card (their background's factor included), then how far it reaches when that is past a hand's reach, and that it leaves a creature bleeding when it does. An item that is no weapon has no such row. The same with exactly 1 player offline.

#### Scenario: Solo, the machete and the knife
- **GIVEN** exactly one player, offline, with a machete and a knife
- **WHEN** each card shows
- **THEN** the machete's says "Golpe: 20 · sin que te vea: 60" and the knife's "Golpe: 10 · sin que te vea: 50"

#### Scenario: Reach and cuts
- **GIVEN** a spear and a broken bottle
- **WHEN** each card shows
- **THEN** the spear's says it reaches 2 steps and the bottle's that it leaves a creature bleeding

#### Scenario: Not a weapon
- **GIVEN** a coconut
- **WHEN** its card shows
- **THEN** there is no hit row
