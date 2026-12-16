## ADDED Requirements

### Requirement: The crew in the water's look
Each swimmer of an anchored boat's crew SHALL be drawn on every peer as one of the squad's soldier looks (`GuardacostasArt.soldier_looks`, dealt by the swimmer's number) composed as a player's and shown in the player's SWIM pose, lowered as a swimmer is, with the swimmer's ripple ring at the waterline, facing along its circle and animated while it swims. No new art is drawn: the boat is its own hull, still. The drawing reads the keeper and the clock and changes nothing.

#### Scenario: Three in the water
- **GIVEN** an anchored boat with a crew of three
- **WHEN** a peer draws the island
- **THEN** three soldier figures swim round the boat in the swim pose with their ripple rings, each with its own look
