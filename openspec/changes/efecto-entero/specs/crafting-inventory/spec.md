## ADDED Requirements

### Requirement: Drain multipliers
An item effect that multiplies a meter's drain SHALL make that player's thirst or hunger drain that many times as fast for its seconds. A second multiplier on the same meter SHALL keep the stronger multiplier and the longer time.

#### Scenario: A lone player eats manchineel
- **GIVEN** one offline player eating a manchineel
- **WHEN** the use ends
- **THEN** their thirst drains twice as fast for 60 s, then as before

### Requirement: Rolled outcomes
The effects of one use that share a positive roll group SHALL be rolled once: one roll picks at most one of them, weighted by their chances, and the rest of the weights picks none. Effects outside a group run as before.

#### Scenario: A lone player eats a beach mushroom
- **GIVEN** one offline player eating a beach mushroom (visions 0.4, +10 hunger 0.6, one group)
- **WHEN** the roll lands in the first 0.4
- **THEN** they see visions and gain no hunger
- **AND** when it lands above it, they gain 10 hunger and see no visions

### Requirement: A use that needs a fire says so
A use refused because no lit fire is near SHALL show "Hace falta un fuego al lado." ("You need a fire close by.") instead of the generic refusal.

#### Scenario: Wild tobacco with no fire
- **GIVEN** one offline player with wild tobacco and no fire near
- **WHEN** they press use
- **THEN** the refusal line names the fire
