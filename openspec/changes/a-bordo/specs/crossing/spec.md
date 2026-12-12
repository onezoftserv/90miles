# Spec Delta

## ADDED Requirements

### Requirement: The cutter's sprite
The cutter SHALL be drawn from a sprite sheet made by the art pipeline (`tools/art`). Its frames are side-on, with the bow toward the vessel, so the hull is mirrored on the east side:
- while called, its lamp blinks lit and dark;
- in the sweep, its lamp is lit;
- in the chase, its siren flashes;
- as it leaves, it trails its wake.

Each frame is picked from the cutter's phase and the crossing clock, so every peer shows the same frame. The rows under its water line are cut like the deck's. The searchlight SHALL still be drawn in code under the hull: a cone from the sheet's lens pixel to the beam's lane, then the band down the sea. Solo the same.

#### Scenario: Solo, the cutter sweeps
- **GIVEN** one offline player on a crossing whose cutter comes from the east
- **WHEN** its sweep begins
- **THEN** the cutter's sprite shows mirrored at the east edge with its lamp lit, and the beam starts at its lens
