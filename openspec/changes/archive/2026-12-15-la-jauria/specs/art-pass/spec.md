# Spec Delta

## ADDED Requirements

### Requirement: The feral dog drawn side-on
The feral dog SHALL be drawn from a hand-drawn side-on sheet of 24×16 frames in the master palette with the black creature outline: the stray dog's body with a dark brindle coat and eyeshine, as `idle` (3 frames), `move` (4), `growl` (2), `set` (2, crouched to spring) and `den` (2, lying, head up). FEAST, CALM and COWED play the `den` frames. Frames are mirrored while its synced facing points left. A solo player sees the same.

#### Scenario: A night on a client
- **GIVEN** a client drawing a feral dog that lies at its den, growls at a player, then by night crouches and darts at them, then eats a fish
- **WHEN** it draws each
- **THEN** it plays `den`, then `growl` facing the player, then `set` with the creature tell, then `move`, then `den`, each mirrored when the dog faces left
