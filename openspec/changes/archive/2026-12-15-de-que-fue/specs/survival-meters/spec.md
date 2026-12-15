## MODIFIED Requirements

### Requirement: Cause ids
Every loss of health SHALL name one cause id: `thirst` (health lost while thirst is empty), `hunger` (health lost while hunger is empty), `drowning` (a swimmer with no energy left in a crossing), `rock` (a swimmer cut on a rock in a crossing), `debris` (a swimmer hit by floating wood in a crossing), `rotten` (the harm of food eaten podrido), `poison` (a poison eaten or drunk, such as the manzanillo), the attacking creature's id (`reef_shark` for a strike or a crossing bite, `land_crab` for a pinch), or `other` (a loss that names nothing, and a death with no recorded cause). An effect that takes health names its cause in its data (a fixed id or a creature id), and the content check refuses one that takes health with no cause or names something that is not a cause. A loss spread over time records its cause at every step. A player whose thirst and hunger are both empty is recorded as dying of thirst. Heat, energy and morale never take health, so none of them is a cause. A creature added as data names its own cause with its id, with no script change. Each fixed id has a Spanish label: "sed", "hambre", "ahogamiento", "desconexión", "causa desconocida", "las piedras", "palos en el agua", "comida podrida" and "veneno".

#### Scenario: Drowning in a crossing
- **GIVEN** a 1-player crossing with the rider in the water at 0 energy and 100 health
- **WHEN** 10 s pass
- **THEN** the rider is dead and the cause is `drowning`, and after 9.9 s they were still alive

#### Scenario: A shark bite in a crossing
- **GIVEN** a 1-player crossing with the rider in the water at 25 health
- **WHEN** the shark pass bites them
- **THEN** the rider is dead and the cause is `reef_shark`

#### Scenario: A rock cuts a lone swimmer
- **GIVEN** a 1-player swim crossing with the swimmer at 10 health in the line of a rock
- **WHEN** the rock passes over them
- **THEN** the swimmer is dead, the cause is `rock` and its label is "las piedras"

#### Scenario: Floating wood hits a lone swimmer
- **GIVEN** a 1-player swim crossing with the swimmer at 4 health in the line of floating wood
- **WHEN** the wood passes over them
- **THEN** the swimmer is dead and the cause is `debris`

#### Scenario: Rotten food
- **GIVEN** a solo player on land with health 5 and thirst and hunger kept full
- **WHEN** they eat food podrido (12 health over 20 s) and 22 s pass
- **THEN** after 9 s they were in a last stand, and now they are dead and the cause is `rotten`

#### Scenario: The manzanillo
- **GIVEN** a solo player on land with health 10 and thirst and hunger kept full
- **WHEN** they eat a manzanillo (50 health over 60 s) and 30 s pass
- **THEN** the player is dead and the cause is `poison`

#### Scenario: Poison that names nothing
- **GIVEN** a solo player on land with health 10
- **WHEN** they are poisoned by a loss that names no cause (20 health over 30 s) and 27 s pass
- **THEN** the player is dead and the cause is `other`, and after 16 s they were in a last stand

#### Scenario: The content check asks for a cause
- **GIVEN** an effect that adds -10 to health
- **WHEN** it names no cause, or names `tiburon_volador`
- **THEN** the content check reports one problem; naming `poison` or `reef_shark` reports none

#### Scenario: Empty meters that do not kill
- **GIVEN** a solo player with energy and morale at 0, heat 100, and thirst and hunger kept full
- **WHEN** 5 minutes pass
- **THEN** the player is alive with full health and no cause

#### Scenario: Solo dies of hunger
- **GIVEN** a solo player with hunger 0 and thirst kept full
- **WHEN** their health runs out and the last stand ends
- **THEN** the player is dead and the cause is `hunger`

#### Scenario: Thirst and hunger together
- **GIVEN** a solo player with thirst 0 and hunger 0
- **WHEN** they die
- **THEN** the cause is `thirst`
