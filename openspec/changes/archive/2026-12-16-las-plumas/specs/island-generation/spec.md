# Spec Delta

## ADDED Requirements

### Requirement: The bird colony's feathers
The rocky key's bird colony (`colonia_de_aves`) SHALL lay 4 gull feathers among its nests (`docs/ISLANDS.md` §5 "Bird colony | Eggs ×40, feathers, gull swarms"):
- one unit to a pick-up;
- on cliff-top or rock cells within 4 tiles of the colony, each pick-up a cell of its own;
- in a group of their own (`plumas`);
- laid again each dawn, as the eggs are.

The feathers SHALL be laid after every other pick-up of the island and with the pick-ups' own dice (content-data "A loot row laid last"). So a rocky key keeps, on every run seed, the POIs, eggs, driftwood, rain cups, flotsam, binoculars and routes it held before the feathers came. Only the feathers' pick-ups and the island's text, which lists them, change.

The creature posts are rolled on the island as built and keep clear of every pick-up, the feathers included. So on a given seed the gull colonies round the colony, and the posts rolled after them (the iguanas), may stand on other cells than before. Their numbers and rules do not change.

Where fewer than 4 cells are free, the colony SHALL lay as many feathers as fit, and the island is never rejected for them.

The quarry (`cantera`) has no colony and SHALL lay no feathers. Nothing else on any island changes.

The count is the same for any party size: feathers are neither food nor water, so they do not scale with the party or thin by stage. With exactly 1 player, offline, the colony lays the same 4 feathers.

#### Scenario: Solo, the colony's feathers
- **GIVEN** island 4 of `rock_colony` generated as the bird colony for a 1-player run, for each of run seeds 1 to 40
- **WHEN** its pick-ups are read
- **THEN** it holds exactly 4 gull feathers, one to a pick-up, each on a cliff-top or rock cell within 4 tiles of the colony's anchor and on no other pick-up's cell, and each comes back each dawn

#### Scenario: Nothing else on the key moves
- **GIVEN** the rocky keys of run seeds 1 to 40, generated with the colony's feather row and without it
- **WHEN** their POIs, pick-ups other than the feathers, routes and attempt counts are compared
- **THEN** they are the same

#### Scenario: The quarry has no feathers
- **GIVEN** the shipped `rock_colony` chain with the quarry pinned
- **WHEN** island 4 is generated for run seeds 1 to 10
- **THEN** it holds no gull feather

#### Scenario: Solo, a fire on the bare rock
- **GIVEN** one offline player on a rocky key with no dry grass and no lighter, holding 2 driftwood
- **WHEN** they pick up a feather at the colony and hold the fogatica's ground craft on rock
- **THEN** a fogatica stands lit and the feather is spent
