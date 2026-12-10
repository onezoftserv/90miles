# Spec Delta

## ADDED Requirements

### Requirement: Leak drops on the deck
Each open leak SHALL be drawn with a water drop over its jet, centred over the leak and dripping in steps of the plan clock, so every peer that draws the crossing reads each open leak at a glance. The drop is the same glyph and colour as the drops by the raft chip. Drawing only: it reads the leaks the crossing already holds and changes nothing. Solo, the lone rider's leaks are marked the same way.

#### Scenario: A solo raft with two leaks
- **GIVEN** a solo raft crossing, offline, with exactly 1 player
- **WHEN** two leaks open
- **THEN** a drop is drawn above each leak's place, and none when the raft is dry

#### Scenario: Plugging removes the drop
- **GIVEN** two leaks marked
- **WHEN** the rider plugs one
- **THEN** one drop is left, over the leak still open
