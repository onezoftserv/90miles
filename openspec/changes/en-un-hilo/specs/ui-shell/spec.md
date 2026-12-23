## ADDED Requirements

### Requirement: Red edges on the brink
While the body whose meters the HUD shows is alive with 25 Salud or less, or 40 or less while a drain is taking it, the screen edges SHALL stay red under the HUD's windows, deeper the less is left. The red SHALL breathe slowly and never go out while it lasts, and hold steady with "Reducir destellos" on. It SHALL clear within a second once there is more. The numbers are `hurt_cue_tuning.tres`'s (`brink_*`). Solo shows it the same way with exactly 1 player, offline.

#### Scenario: Solo, dying of thirst
- **GIVEN** one offline player with no water left in them and Salud falling
- **WHEN** it reaches 40
- **THEN** the edges turn red and stay, deeper each second, until they drink or fall

#### Scenario: A remedy clears it
- **GIVEN** a player at 20 Salud with red edges
- **WHEN** a remedy takes them to 60
- **THEN** the edges are clear within a second

#### Scenario: Hurt and safe
- **GIVEN** a player at 38 Salud whom nothing is draining
- **THEN** the edges are clear

#### Scenario: Reduce flashes
- **GIVEN** a player with "Reducir destellos" on at 10 Salud
- **THEN** the edges are red and do not change from one frame to the next
