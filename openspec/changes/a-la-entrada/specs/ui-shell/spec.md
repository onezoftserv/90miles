## ADDED Requirements

### Requirement: The way in is drawn
The title SHALL show the game's name as a drawn logo at the screen's own pixels. Every button of the title and of the run menu SHALL have a picture of its own before its words. The title's ways to play stand in one column and the other four buttons in two columns under them, below the horizon with or without a run to go on with. The description panel, with the red band under it when hosting failed, SHALL stand beside the focused button, clear of the menu, the raft and the version. The goal for next time SHALL stand on a dark plate over the horizon, with the objective's flag, as wide as its words and two rows at the most; with none there is no plate.

#### Scenario: The title, exactly 1 player, offline
- **GIVEN** a solo player with a run on island 3, in Spanish or in English
- **WHEN** the title shows
- **THEN** the logo is over the nine buttons, each with its own picture and its words whole, and the last ends over the version's row

#### Scenario: The hint follows the focus
- **WHEN** the focus moves from "Jugar solo" to "Salir"
- **THEN** the panel moves level with it, inside the view and clear of the raft

#### Scenario: Walking it with a gamepad
- **GIVEN** the focus on "Recuerdos"
- **WHEN** the player presses down, right and down on the D-pad
- **THEN** the focus is on "Ajustes", then "Controles", then "Salir"

#### Scenario: The run menu
- **GIVEN** a solo run, offline
- **WHEN** the player presses Esc
- **THEN** each button shows its picture and its words, inside one window with room round them

### Requirement: Each choice beside its name
"Ajustes", "Comodidad" and "Sonido" SHALL show each choice on the same row as its name, and a volume as ten cells, one lit for each 10 %, with its number at the end of the row. "Ajustes" SHALL be as wide in a run as on the title, end where its rows do and stay in the middle of the view. A check box stands level with its words, and a text field that takes the focus has its caret after what is written.

#### Scenario: A volume turned down, exactly 1 player, offline
- **GIVEN** the music at 100 % in "Sonido"
- **WHEN** the player presses its "-"
- **THEN** nine cells are lit and the row reads "90 %"

#### Scenario: Settings in a run
- **GIVEN** a solo run with the run menu open
- **WHEN** the player opens "Ajustes"
- **THEN** the dark window is as wide as the title's, shorter by the rows it leaves out, and in the middle of the view

### Requirement: Keys drawn as caps in the Controles card
The Controles card SHALL draw each key and each gamepad button as a cap, as the HUD's prompts do, and SHALL lay a band under every other row.

#### Scenario: A row with two keys
- **GIVEN** a solo player on the title, offline
- **WHEN** they open "Controles"
- **THEN** "Agacharse, bucear" shows a cap for Ctrl and one for C, and one for B and one for LT under "Mando"
