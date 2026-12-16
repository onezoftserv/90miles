## ADDED Requirements

### Requirement: The galleguito's frames
The galleguito SHALL be drawn from the island gull's sheets, with no picture of its own: standing frames while it stands on a head, whether or not its rider walks, and the spread-wing flight frames while it circles, hops and hovers, lifted 14–16 px above a shadow that stays on the deck. No shadow is drawn under it on a head. Every animation keeps the creature frame budget. A solo player sees the same.

#### Scenario: Standing on a walking rider
- **GIVEN** a 1-player final crossing with the galleguito perched on the player
- **WHEN** the player walks across the deck
- **THEN** the gull plays a standing perch animation for its facing, never a flight or walk one, and shows no shadow

#### Scenario: Circling the deck
- **GIVEN** a 1-player final crossing as the galleguito arrives
- **WHEN** it circles the deck before landing
- **THEN** it plays a flight animation for its facing, its feet 14–16 px above its shadow, which stays on the deck
