## MODIFIED Requirements

### Requirement: HUD bars
The local player's screen SHALL show six labelled bars in Spanish, Salud first, then Sed, Hambre, Energía and Ánimo, and Calor last, apart from them, each with a 7×7 picture of its own before its label (a heart, a drop, a drumstick, a bolt, a face and a thermometer), the label left of its bar and the value right of it, each bar filled to its meter's value out of 100 and updated when the value changes, readable at 640×360 in the committed pixel font. Calor is a thermometer: it fills as heat rises, and its empty track is tinted by zone instead of the meters' plain empty colour (calm below the warning step at 50, warning from 50, critical from 75), with a notch standing 1 px above and below the bar at 50 and at 75. While the local player has sunstroke, their screen is blurred and an "Insolación" row says why ("Sunstroke tag on the HUD").

#### Scenario: Bars follow the meters
- **GIVEN** the HUD of a player with thirst 100
- **WHEN** thirst drops to 40
- **THEN** the Sed bar shows 40 of 100

#### Scenario: Heat fills up
- **GIVEN** the HUD of a player with heat 0
- **WHEN** heat rises to 75
- **THEN** the Calor bar is three quarters full

#### Scenario: Only the sunstruck player's screen blurs
- **GIVEN** the HUD of player A and a teammate B
- **WHEN** B gets sunstroke and A does not
- **THEN** A's screen is not blurred, and it blurs once A gets sunstroke

#### Scenario: Salud comes first, Calor last
- **GIVEN** the HUD of a solo player, offline, with exactly 1 player
- **WHEN** the meters are drawn
- **THEN** the rows read Salud, Sed, Hambre, Energía, Ánimo and Calor from the top, each with a picture no other row has, its label left of its bar and the value right of it

#### Scenario: A cool player's thermometer is not empty
- **GIVEN** the HUD of a solo player, offline, with exactly 1 player, whose heat is 2
- **WHEN** the Calor row is drawn
- **THEN** its track shows the calm, warning and critical zones in their own tints, the notches stand at 50 and 75, and no part of the track is the meters' plain empty colour
