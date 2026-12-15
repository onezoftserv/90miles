# Spec Delta

## ADDED Requirements

### Requirement: Poison and burns drain health
While a player is poisoned or burnt by an item (crafting-inventory "Harm from items"), the host SHALL take the effect's health evenly over its time, every tick, so the loss is a drain and not a hit. Like bleeding, it never takes the last point: at 1 health or less it takes nothing, so it never downs or kills and names no cause of death. Starting it again while it is on starts its time again; a cure ends it and its drain at once; when its time is up it ends on its own. Solo the same, offline.

#### Scenario: Poison at low health
- **GIVEN** a solo player, offline, at 5 health
- **WHEN** they are poisoned by canned meat and 40 s pass
- **THEN** they have 1 health and are neither down nor dead

#### Scenario: The guao's burn
- **GIVEN** a solo player at 100 health
- **WHEN** they pick up a guao and 10 s pass
- **THEN** they are burnt and have 95 health; sábila ends the burn
