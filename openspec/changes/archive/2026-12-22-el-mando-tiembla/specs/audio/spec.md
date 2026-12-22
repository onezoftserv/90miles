## ADDED Requirements

### Requirement: The gamepad shakes with what happens to its player
A sound in the bank MAY say how a gamepad shakes with it: its light and its heavy motor, 0 to 1, and for how long, at most 0.5 s and never for a loop. When such a sound plays on this peer and the last thing its player pressed was a gamepad, that gamepad SHALL shake so, less for a sound placed far off. No other gamepad shakes, none does while the player uses keys, and the volume changes nothing. It never changes the simulation.

#### Scenario: A hit
- **GIVEN** exactly 1 player, offline, with a gamepad in hand
- **WHEN** a crab hits them
- **THEN** that gamepad shakes for a moment, and more for a bigger blow

#### Scenario: Keys in hand
- **GIVEN** a gamepad plugged in and a player who uses the keyboard
- **WHEN** they are hit
- **THEN** the gamepad stays still
