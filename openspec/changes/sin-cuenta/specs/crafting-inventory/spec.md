## MODIFIED Requirements

### Requirement: Flint and steel light a fire
Flint and steel SHALL be a fast tool for the fire: a player carrying them builds a fire in 10 s of work instead of the recipe's 30 s, and the flint never wears out: spending a use of an item with no use counter counts nothing off, so its slot never shows fewer than 0 uses. The lighter stays the faster tool (1 s, 20 uses). A solo player builds the fire alone.

#### Scenario: A solo player's fire with flint and steel
- **GIVEN** one offline player carrying flint and steel, three driftwood and dry grass, and no lighter
- **WHEN** they build a fire
- **THEN** the fire takes 10 s of work, and the flint and steel are still in their inventory afterwards with no use counted below zero
