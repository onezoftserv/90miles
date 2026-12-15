# Spec Delta

## ADDED Requirements

### Requirement: The iguana drawn side-on
The iguana SHALL be drawn from a hand-drawn side-on sheet of 16×16 frames in the master palette with the black creature outline: `idle` (two frames, the head bobbing), `move` (two), `bask` (flat on its belly, eyes shut), `bay` (head up, jaws open, the dewlap out) and `cower` (pressed flat, eyes open). The frames face right and are mirrored while its synced facing points left, so every peer sees which side its tail is on. Its windup is drawn as every creature's tell. The raw iguana has a hand-drawn icon that meets the item icon rules (parts at least 3 px thick, a black edge ring). A solo player sees the same.

#### Scenario: Which way it looks
- **GIVEN** a client drawing an iguana that rests facing left, then basks at noon, then is cornered
- **WHEN** it draws each
- **THEN** it plays `idle` mirrored, then `bask` mirrored, then `bay` facing the player it bites
