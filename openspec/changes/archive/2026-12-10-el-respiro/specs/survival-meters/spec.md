# Spec Delta

## MODIFIED Requirements

### Requirement: Energy
Energy SHALL drain per activity (swim 3/s, run 0.5/s, and work on a build at its work cost: 1/s on a raft stage, crafting-inventory "Work costs") and restore +50 per sleep (a full night in shelter), +10 per meal (anything that restores hunger) and by a breather ("Catching your breath"). It does not regenerate otherwise. At 0 the player can only crawl, and works a build that costs energy at its slow-work factor (raft: a quarter speed), paying only its thirst. (`docs/GAME_DESIGN.md` §4 "building 1/s" is the raft's work cost.)

#### Scenario: Running out of energy
- GIVEN a player on land with energy 5
- WHEN they run for 10 s
- THEN energy is 0 and they can only crawl

#### Scenario: A meal
- **GIVEN** a player with energy 40 and hunger 50
- **WHEN** they eat food that restores 20 hunger
- **THEN** hunger is 70 and energy is 50

#### Scenario: A night's sleep
- **GIVEN** a player with energy 20
- **WHEN** they sleep a full night in shelter
- **THEN** energy is 70

#### Scenario: A raft stage
- **GIVEN** a solo player with energy 100 at a raft site whose first stage's inputs are in
- **WHEN** they hold interact on it for its 30 s
- **THEN** energy is 70

## ADDED Requirements

### Requirement: Catching your breath
A player who keeps their hands off the controls (no move direction, interact not held) SHALL start a breather after `breather_delay_s` (5 s): energy then comes back at `breather_energy_per_s` (0.5 per second) up to `breather_energy_cap` (25), and never past the starving cap. The player may stand on land or float in the water; a breather SHALL NOT run while they swim under their own power, craft, ride a crossing, lie downed, stand in a last stand, are held captive, or lie in a siesta or asleep (rest-and-sleep gives its own energy). Any energy spent, a move direction or a held interact SHALL end the breather and start the wait again. The ordinary drains (thirst, hunger, heat) go on during it. The three numbers are data in `survival_tuning.tres`; a delay or a rate of 0 turns the rule off. Only the host runs it; energy reaches clients as it always does. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, out of strength with nothing to eat
- **GIVEN** one offline player on land with energy 0 and no food
- **WHEN** they stand still for 5 s, then 20 s more
- **THEN** energy is 0 after the 5 s and 10 after the rest, and they walk instead of crawling

#### Scenario: The cap
- **GIVEN** a player with energy 24 standing still
- **WHEN** 60 s pass
- **THEN** energy is 25

#### Scenario: Never lowers
- **GIVEN** a player with energy 60 standing still
- **WHEN** 60 s pass
- **THEN** energy is 60

#### Scenario: Effort starts the wait again
- **GIVEN** a player with energy 0 who has stood still for 4 s
- **WHEN** they take a step, then stand still for 4 s
- **THEN** energy is still 0

#### Scenario: Floating
- **GIVEN** a player in the water with energy 0 and no move direction
- **WHEN** 15 s pass
- **THEN** energy is 5

#### Scenario: Not on a crossing
- **GIVEN** a player riding a crossing with energy 0 and hands off the controls
- **WHEN** 30 s pass
- **THEN** energy is 0

#### Scenario: Starving
- **GIVEN** a player with hunger 0 (starving cap 50) and energy 0, standing still
- **WHEN** 120 s pass
- **THEN** energy is 25
