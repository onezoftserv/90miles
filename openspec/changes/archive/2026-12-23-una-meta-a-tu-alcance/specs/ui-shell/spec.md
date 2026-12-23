## ADDED Requirements

### Requirement: The goal on the title
From an install's first finished run on, the title screen SHALL show, under the game's name and over the menu, the thing to try next that the last run's summary ended on ("The closest thing to win"), in at most two rows. Before the first run, and with nothing left to win, it shows none. The same with exactly 1 player, offline.

#### Scenario: Solo, back another day
- **GIVEN** exactly one player offline whose last summary ended on "Pa' la próxima: Medalla de la Caridad."
- **WHEN** the game is opened again
- **THEN** the title shows the same line, over "Jugar solo" or "Seguir el viaje"

#### Scenario: A new install
- **GIVEN** an install that has finished no run
- **WHEN** the title shows
- **THEN** it has no such line
