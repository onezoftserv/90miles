## MODIFIED Requirements

### Requirement: Title screen
The title screen SHALL show the logo over an animated sea, the buttons "Jugar solo", "Hospedar partida", "Unirse", "Ajustes", "Controles", "Créditos" and "Salir", a panel describing the focused button, and the game version. The first button has focus on arrival, unless the first-launch name window is open over the menu. While a solo run waits (core-services "The solo run kept in a file") "Seguir el viaje" SHALL stand first, its line naming the island and the day.

#### Scenario: Focus describes the option
- **GIVEN** the title screen
- **WHEN** the focus moves to "Hospedar partida"
- **THEN** the description panel explains hosting and that others join by IP on UDP port 7777

#### Scenario: Credits offered offline
- **GIVEN** a solo player on the title screen, offline, with no session
- **WHEN** the focus moves to "Créditos"
- **THEN** it sits between "Controles" and "Salir", the description panel says it lists who made the game's art and fonts and under which licences, and no network port is opened

#### Scenario: Controls offered offline
- **GIVEN** a solo player on the title screen, offline, with no session
- **WHEN** they pick "Controles"
- **THEN** the Controles card shows on paper, no network port is opened, and Esc returns to the title with "Controles" focused

#### Scenario: A run waits
- **GIVEN** a solo player who left a run on island 3, day 4
- **WHEN** the title shows
- **THEN** "Seguir el viaje" is first with the focus and its line says island 3, day 4

#### Scenario: A new run over the one that waits
- **GIVEN** a solo player with a run waiting
- **WHEN** they pick "Jugar solo"
- **THEN** the game asks "¿Empezar otro viaje?", saying the other is lost, with "Cancelar" focused

### Requirement: Run menu
The run menu SHALL offer "Seguir", "Libreta" (libreta-page, "Libreta page"), "Mapa" (el-mapa, "The map page"), "Ajustes", "Controles" and "Abandonar viaje", with "Seguir" focused when it opens. Its tab reads "Pausa" in solo and "Menú" in co-op, with "La partida sigue." under it. "Ajustes" and "Controles" open inside it in the dark run look, and Ajustes holds every setting but the name. Esc and the gamepad back button close one layer: an open view, else the menu. A solo run also has "Guardar y salir".

#### Scenario: Solo menu
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player presses Esc
- **THEN** the menu shows "Pausa" and the seven buttons with "Seguir" focused, and the simulation is frozen

#### Scenario: Co-op menu
- **GIVEN** a host with a client in a run
- **WHEN** the host presses Start on the gamepad
- **THEN** the host's menu shows "Menú", the line "La partida sigue." and six buttons, with no "Guardar y salir", and nothing pauses

#### Scenario: Settings from a run
- **GIVEN** a solo run with the run menu open
- **WHEN** the player picks "Ajustes" and ticks "Reducir destellos"
- **THEN** the setting is saved and applies at once, the view is a dark window with no name field, and Esc returns to the menu with "Ajustes" focused

#### Scenario: Esc closes one layer
- **GIVEN** a solo run with the run menu open on "Controles"
- **WHEN** the player presses Esc twice
- **THEN** the first press returns to the menu and the second closes it and resumes the run

#### Scenario: Seguir
- **GIVEN** a solo run with the run menu open
- **WHEN** the player picks "Seguir"
- **THEN** the menu closes and the run goes on from where it stopped

## ADDED Requirements

### Requirement: Leaving a run for later
In solo "Guardar y salir" SHALL ask first, saying where the run goes on and what is lost, with "Cancelar" focused. Confirming keeps the run and shows the title. At sea, caught, or fallen, the menu SHALL say why not and ask nothing. When the file can't be written the run SHALL go on and a notice say so.

#### Scenario: Solo leaves
- **GIVEN** a solo run, offline, with exactly 1 player on an island
- **WHEN** they pick "Guardar y salir" twice
- **THEN** the title shows with "Seguir el viaje" focused

#### Scenario: At sea
- **GIVEN** a solo player crossing on a raft
- **WHEN** they pick "Guardar y salir"
- **THEN** the menu says there is nowhere to stop on the open sea and stays open
