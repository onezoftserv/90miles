## MODIFIED Requirements

### Requirement: Crouch and run by one press
With "Agacharse y correr con un toque" a press of crouch SHALL duck the player until the next press, and a press of run SHALL make them run until the next press or until they have stood still for 0.5 s. A dive begun by one press lasts until the next press or the end of the air, and the next dive takes a press of its own. Walking into the water while ducked does not dive. With the option on or off, the press that closes the run menu, or a page opened from play, SHALL begin no crouch, no run and no hold; a crouch held down since before the menu opened goes on after it.

#### Scenario: Past the guard
- **GIVEN** exactly 1 player with the option on
- **WHEN** they press crouch once and walk
- **THEN** they walk crouched until they press it again

#### Scenario: Out of air
- **GIVEN** a player diving by one press
- **WHEN** the air runs out
- **THEN** they come up, and one press dives again

#### Scenario: B puts the map away
- **GIVEN** exactly 1 player, offline, with a gamepad, the option on and the map open
- **WHEN** they close it with B
- **THEN** the run goes on with the player standing, and the next B ducks them
