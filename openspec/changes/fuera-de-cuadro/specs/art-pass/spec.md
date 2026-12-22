## ADDED Requirements

### Requirement: Creatures out of the picture are drawn less often
On each peer, a creature on the screen or within 96 px of it SHALL have its look worked out every frame. One farther away SHALL have it worked out at least every 0.15 s. Its first frame SHALL be drawn wherever it is.

#### Scenario: One offline player walks toward a far crab
- **GIVEN** one offline player and a crab well outside the screen
- **WHEN** the player walks until the crab comes onto the screen
- **THEN** the crab is drawn every frame from before it is seen, in the pose and place it has then
