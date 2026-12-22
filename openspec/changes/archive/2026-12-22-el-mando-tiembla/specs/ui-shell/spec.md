## ADDED Requirements

### Requirement: Vibration setting
"Comodidad" SHALL have "Vibración del mando", on at a fresh install, saved and applied at once, on this computer only. It SHALL shake the gamepad in hand once as it is turned on, and with it off no gamepad shakes.

#### Scenario: Off
- **GIVEN** a player with a gamepad who unticks "Vibración del mando"
- **WHEN** they are hit, now or after the next launch
- **THEN** the gamepad stays still
