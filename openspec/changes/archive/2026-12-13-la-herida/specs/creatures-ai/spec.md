# Spec Delta

## ADDED Requirements

### Requirement: A cut bleeds
When a player's weapon hit lands on a creature that lives, each status-applying hit effect whose status has a creature rate in the combat tuning SHALL cut the creature for the effect's time at that rate. A new cut SHALL keep the longer time and the stronger rate, never their sum. Other hit effects SHALL do nothing to a creature. Solo: one offline player's cut follows the same rules.

#### Scenario: The bottle's cut bleeds the moray
- **GIVEN** one offline player holding a broken bottle next to a moray with 20 health that is after them
- **WHEN** the player's swing lands
- **THEN** the moray has 12 health, bleeds, and 5 s later has 7

#### Scenario: A new cut keeps the longer time
- **GIVEN** a moray cut 6 s ago by a broken bottle
- **WHEN** a second bottle hit lands on it
- **THEN** it bleeds 10 s more at 1 health a second, not 2

#### Scenario: A knife leaves no cut
- **GIVEN** one offline player holding a knife next to a moray that is after them
- **WHEN** the player's swing lands
- **THEN** the moray does not bleed

### Requirement: Bleeding drains and kills like a blow
A cut creature SHALL lose health every second of its cut while it is asleep, tangled, fleeing or a boss, without turning on anyone again and without a hit flash. At no health left it SHALL die as from a blow: its loot and what it stole land where it is, the run counts the kill and every peer sees the puff.

#### Scenario: Bleeding runs under a net
- **GIVEN** a moray with 20 health, cut for 10 s at 1 a second, tangled in a net
- **WHEN** 1 s passes
- **THEN** it has 19 health

#### Scenario: Bleeding kills
- **GIVEN** a moray with 5 health left and a cut
- **WHEN** 5 s pass
- **THEN** it dies, its loot lies where it was and the run's record counts one moray killed

### Requirement: Every peer sees the drip
Every peer SHALL draw a bleeding creature dripping red from the synced bleeding state alone, and stop drawing it when the cut ends. Drawing never changes the simulation.

#### Scenario: A client sees a cut drip
- **GIVEN** a host and a client, and a moray the client's player cuts with a bottle
- **WHEN** the cut lands
- **THEN** the client's moray is drawn bleeding until the cut's time is up, then not
