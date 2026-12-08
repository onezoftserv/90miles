## MODIFIED Requirements

### Requirement: Hunger
Hunger SHALL drain 0.05/s (3/min), ×2 while crafting or swimming. At 0, the energy cap is 50: energy above 50 drops to 50 and cannot rise past it until hunger is above 0; and health drains 0.2/s (`starving_health_per_s` in `survival_tuning.tres`) until hunger is above 0, so a full-health player lasts 500 s on an empty stomach. Hunger empties from full in about 33 minutes at rest, so the drain is a late-run cost, never a timer on the first islands. Foods restore per `docs/GAME_DESIGN.md`. Raw crab and raw fish have a 30% poison chance (−20 health over 30 s) unless the eater is a Pescador. (Rate changed from 0.5/min in `docs/GAME_DESIGN.md` §4.) The same holds with exactly 1 player, whose health reaching 0 is a last stand as from any other cause.

#### Scenario: Pescador eats raw fish
- GIVEN a Pescador
- WHEN they eat raw fish
- THEN there is no poison chance

#### Scenario: Crafting doubles hunger
- **GIVEN** a player with hunger 50
- **WHEN** they craft for 60 s
- **THEN** hunger is 44

#### Scenario: Starving caps energy
- **GIVEN** a player at rest with energy 80 and hunger 0.5
- **WHEN** 10 s pass and then they gain 20 energy
- **THEN** hunger is 0 and energy is 50

#### Scenario: Solo starves slowly
- **GIVEN** a solo player with hunger 0, thirst kept full and health 100
- **WHEN** 300 s pass
- **THEN** health is 40, and after 500 s they are in a last stand

#### Scenario: Eating stops the drain
- **GIVEN** a solo player with hunger 0 and health 98
- **WHEN** they eat and 10 s pass
- **THEN** health is still 98

### Requirement: Cause ids
Every loss of health SHALL name one cause id: `thirst` (health lost while thirst is empty), `hunger` (health lost while hunger is empty), `drowning` (a swimmer with no energy left in a crossing), the attacking creature's id (`reef_shark` for a strike or a crossing bite, `land_crab` for a pinch), or `other` (poison, item effects, and a death with no recorded cause). A player whose thirst and hunger are both empty is recorded as dying of thirst. Heat, energy and morale never take health, so none of them is a cause. A creature added as data names its own cause with its id, with no script change. `hunger` has its own lines in `death_one_liners.tres` and the label "hambre".

#### Scenario: Drowning in a crossing
- **GIVEN** a 1-player crossing with the rider in the water at 0 energy and 100 health
- **WHEN** 10 s pass
- **THEN** the rider is dead and the cause is `drowning`, and after 9.9 s they were still alive

#### Scenario: A shark bite in a crossing
- **GIVEN** a 1-player crossing with the rider in the water at 25 health
- **WHEN** the shark pass bites them
- **THEN** the rider is dead and the cause is `reef_shark`

#### Scenario: Poison
- **GIVEN** a solo player on land with health 10
- **WHEN** they are poisoned (20 health over 30 s) and 27 s pass
- **THEN** the player is dead and the cause is `other`, and after 16 s they were in a last stand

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
