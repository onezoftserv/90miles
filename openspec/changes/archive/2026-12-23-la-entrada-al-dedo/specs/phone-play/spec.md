## ADDED Requirements

### Requirement: The title, the lobby and the pause menu for a finger
On a phone the title SHALL have what is played alone under the left thumb and with others under the right one, and the title, the lobby and the pause menu SHALL have whatever is pressed at least 32 pixels of the picture high and wide, with none over another and nothing cut, however much they hold, in Spanish and in English. On a computer they SHALL stay as their scenes draw them.

#### Scenario: Alone, out of a run and back
- **GIVEN** exactly 1 player in a run on a phone, with no network
- **WHEN** they tap "Guardar y salir" in the pause menu, answer yes, and tap "Seguir el viaje" on the title
- **THEN** the same run goes on

#### Scenario: Everything at once
- **GIVEN** a player with a run waiting whose game was closed suddenly the last time
- **WHEN** the title opens
- **THEN** the run's line, the goal and what went wrong are read whole, and none of them is over a button

#### Scenario: A computer
- **WHEN** the title opens on Windows
- **THEN** its menu is one column where it was, with its hint beside the focused button
