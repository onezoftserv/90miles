## ADDED Requirements

### Requirement: A bush rustles when walked into
When a player walks or runs into a bush cell, the bush's front rows drawn over the body SHALL shake sideways by one pixel either way for about a third of a second and settle at the cell. A crouched or crawling player entering a bush SHALL not rustle it. None of it changes the simulation.

#### Scenario: Solo, into the scrub
- **WHEN** one player offline walks into a bush
- **THEN** the leaves in front of them shake briefly and settle

#### Scenario: Creeping in
- **WHEN** the player crouches into a bush
- **THEN** the bush does not move
