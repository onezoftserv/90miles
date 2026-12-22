## ADDED Requirements

### Requirement: Settings, joining and credits for a finger
On a phone Ajustes, Sonido, Comodidad, Unirse, the credits and the lost connection SHALL be read in the large letters, with whatever is pressed at least 32 pixels of the picture high and wide and nothing cut, whatever they say, in Spanish and in English, from the title and in a run. On a computer they SHALL stay as their scenes draw them.

#### Scenario: Alone in a run
- **GIVEN** exactly 1 player in a run on a phone, with no network
- **WHEN** they open Ajustes from the pause menu and tap "-" beside the volume
- **THEN** the volume goes down one step, its cells show it, and "Volver" is in sight

#### Scenario: The longest reason
- **WHEN** joining fails for any reason the game knows
- **THEN** all of its line is in the window, and "Conectar" and "Volver" are still in it

#### Scenario: A computer
- **WHEN** Ajustes opens on Windows
- **THEN** its place, its letters and its buttons are the ones they were
