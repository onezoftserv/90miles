# Spec Delta

## MODIFIED Requirements

### Requirement: Almendrón route
The almendrón (`routes/almendron.tres`) SHALL be a tended carrier (capacity all) on a beached car at the waterline: its seized drive shaft is freed with a 12 s hold (6 s with pliers in hand), then it takes, one part a use, 4 drums (`tanque_55`), 4 rope, 4 driftwood, 6 nails, 1 propeller (`propela`) and 1 fuel drum (`bidon`), so each crossing spends one fuel jug. Ready, it carries everyone within 6 tiles: vessel CAR 160, not kept; 32–40 s; threat ×1.2, sharks ×0.6, squall ×1.5, and a squall throws the riders off; a patrol watching stops the start. Starting it SHALL make a 25-tile noise at the starter and set the run flag `almendron_a_bordo`. Everything it takes SHALL be on its island: under the car the pliers, the propeller, 6 nails, 2 drums and 2 rope; round the island 2 drums, 2 rope, 4 driftwood and the fuel drum.

#### Scenario: Solo builds and starts it
- **GIVEN** a 1-player run, offline, on a reef that rolled the almendrón
- **WHEN** the player picks up the parts under the car and round the cay, frees the shaft with the pliers in hand (6 s), fits the 20 parts and starts it
- **THEN** the fuel drum is spent, a 25-tile noise is made, `almendron_a_bordo` is set, and the player crosses alone and lands on the next island

#### Scenario: Not ready, not started
- **GIVEN** the car with its shaft freed and every part but the fuel fitted
- **WHEN** a player tries to start it
- **THEN** nothing starts and nothing is spent

#### Scenario: The whole party
- **GIVEN** a host and two clients beside the ready car
- **WHEN** a client starts it
- **THEN** all three leave together, the host's run has `almendron_a_bordo`, and the car is gone on every screen

#### Scenario: Fuel is contested
- **GIVEN** a party whose only fuel drum is also what Caridad's lamp needs
- **WHEN** the drum goes into the car
- **THEN** the lamp still needs fuel from elsewhere; no rule makes the drum free

## ADDED Requirements

### Requirement: Route start effects
A route's `on_start_effects` SHALL apply at the starting player, on the host, once the route is sure to leave (after its items are spent, before the riders depart); a start that is refused applies none.

#### Scenario: The car is heard
- **GIVEN** a solo player starting the ready almendrón
- **WHEN** the route starts
- **THEN** the world event bus records one noise from `almendron` at the player and the run flag `almendron_a_bordo` is set

### Requirement: The almendrón on the reef
The reef chain SHALL roll the almendrón (weight 0.6, never guaranteed) with the beached car `almendron_varado` as its starter POI: on the beach, with 3×3 shade under the chassis and its parts. The raft stays the first route.

#### Scenario: The car comes with its parts
- **GIVEN** the reefs of the first 120 run seeds
- **WHEN** one of them offers the almendrón
- **THEN** it has the car's parts in the car's group, shade round them, water within 8 tiles, and the raft first
