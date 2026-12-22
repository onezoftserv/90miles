## ADDED Requirements

### Requirement: Going on with the party's run
While a co-op run waits, "Hospedar partida" SHALL say so and ask "¿Seguir el viaje del grupo?", naming the island, the day and the companions still alive, with "Seguir" focused, "Viaje nuevo" and "Cancelar". "Viaje nuevo" asks again before the kept run is lost. The lobby of a run gone on with SHALL say its island and day, and to the host who has not come yet; who was in it picks no oficio or look.

#### Scenario: Going on
- **GIVEN** a host whose run with Papo waits on island 2
- **WHEN** they pick "Hospedar partida" and "Seguir"
- **THEN** the lobby says "Sigue el viaje: isla 2, día 1." and that Papo is missing, until he joins

#### Scenario: A new run instead
- **GIVEN** a host whose run waits
- **WHEN** they pick "Viaje nuevo"
- **THEN** "¿Empezar otro viaje?" shows with "Cancelar" focused

#### Scenario: Solo is not asked
- **GIVEN** a solo player, offline, with a co-op run waiting and no solo one
- **WHEN** they pick "Jugar solo"
- **THEN** the oficio window opens with no question

## MODIFIED Requirements

### Requirement: Run menu
The run menu SHALL offer "Seguir", "Libreta" (libreta-page, "Libreta page"), "Mapa" (el-mapa, "The map page"), "Ajustes", "Controles" and "Abandonar viaje", with "Seguir" focused when it opens. Its tab reads "Pausa" in solo and "Menú" in co-op, with "La partida sigue." under it. "Ajustes" and "Controles" open inside it in the dark run look, and Ajustes holds every setting but the name. Esc and the gamepad back button close one layer: an open view, else the menu. Solo and the host of a co-op run also have "Guardar y salir".

#### Scenario: Solo menu
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player presses Esc
- **THEN** the menu shows "Pausa" and the seven buttons with "Seguir" focused, and the simulation is frozen

#### Scenario: Co-op menu
- **GIVEN** a host with a client in a run
- **WHEN** the host presses Start on the gamepad
- **THEN** the host's menu shows "Menú", the line "La partida sigue." and "Guardar y salir", which the client's menu lacks, and nothing pauses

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

### Requirement: Leaving a run for later
"Guardar y salir" SHALL ask first, saying where the run goes on and what is lost, with "Cancelar" focused. Confirming keeps the run and shows the title. While anybody in the run is at sea, caught or fallen, the menu SHALL say why not and ask nothing. When the file can't be written the run SHALL go on and a notice say so.

#### Scenario: Solo leaves
- **GIVEN** a solo run, offline, with exactly 1 player on an island
- **WHEN** they pick "Guardar y salir" twice
- **THEN** the title shows with "Seguir el viaje" focused

#### Scenario: At sea
- **GIVEN** a solo player crossing on a raft
- **WHEN** they pick "Guardar y salir"
- **THEN** the menu says there is nowhere to stop on the open sea and stays open

#### Scenario: A teammate down
- **GIVEN** a host with a client whose player lies downed
- **WHEN** the host picks "Guardar y salir"
- **THEN** the menu says somebody is down and stays open
