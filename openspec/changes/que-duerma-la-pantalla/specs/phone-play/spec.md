## ADDED Requirements

### Requirement: A phone left on a menu may put its screen out
On a phone the game SHALL keep the screen lit in play, with other players in the run and in a lobby. On any menu, alone, it SHALL let the phone put the screen out after 3 minutes with no touch, key or gamepad, and SHALL ask for it lit again at the next one.

#### Scenario: Alone, the phone is put down
- **GIVEN** exactly 1 player with the pause menu open and no network
- **WHEN** 3 minutes pass with no touch
- **THEN** the phone may put its screen out, and the run is there when they come back

#### Scenario: Waiting behind a bush
- **GIVEN** a player in play who touches nothing
- **WHEN** 3 minutes pass
- **THEN** the screen stays lit
