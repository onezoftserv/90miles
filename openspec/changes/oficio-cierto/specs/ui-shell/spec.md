## MODIFIED Requirements

### Requirement: Choosing a background
"Jugar solo" SHALL first open a window headed "¿Qué oficio llevas?" listing every background file by its Spanish name, the saved one marked and focused; choosing one there saves it with the install, closes the window and starts the solo run, and Esc or "Volver" closes it, starts nothing and gives "Jugar solo" the focus back. The lobby SHALL have a row "Tu oficio: <name>", for the host and for every client, that opens the same window over the lobby; choosing there saves it and the row shows it. Ajustes SHALL keep a row "Oficio: <name>" that opens the same window. In every window the focused background shows its description, its skill line, the recipes only it knows ("Sabe hacer: …"), what it starts the run with ("Lleva: …", each item by its Spanish name with its count past one; "Lleva: lo que tiene puesto" for none) and its manía. Choosing one saves it with the install at once and closes the window; Esc or "Volver" closes it keeping the one it had. A fresh install plays the Pescador; a malformed saved value falls back to it. When a run starts, each peer's own player takes the background its install saved: the host checks that the sender owns the player and that the id names a background, keeps the first choice of the run and tells that peer. Inside a run the Ajustes row is hidden, as the name is. Each skill line SHALL name only what the game does for that background. A solo player chooses and plays the same way, offline, with nothing sent.

#### Scenario: Picking the Médico
- **GIVEN** a fresh install with Ajustes open
- **WHEN** the player presses "Oficio: Pescador", focuses "Médico" and presses it
- **THEN** the window showed "Sabe hacer: Suero casero", "Lleva: Sábila ×2, Trapo ×2" and the Médico's manía, the row now reads "Oficio: Médico", and the next solo run's player is a Médico

#### Scenario: Jugar solo asks the oficio first
- **GIVEN** an install that saved the Pescador, at the title
- **WHEN** the player presses "Jugar solo", focuses "Mecánico" and presses it
- **THEN** the window read "¿Qué oficio llevas?" with the Pescador focused and "Lleva: Alicate, Clavos ×4" on the Mecánico, no run had started before the pick, and the run that starts is a Mecánico's, saved with the install

#### Scenario: Volver keeps the title
- **GIVEN** an install that saved the Médico, at the title
- **WHEN** the player presses "Jugar solo", then "Volver"
- **THEN** no run starts, "Jugar solo" has the focus and the Médico is still saved

#### Scenario: A client picks in the lobby
- **GIVEN** a client in the lobby whose install saved the Pescador
- **WHEN** they press "Tu oficio: Pescador" and pick "Médico"
- **THEN** the row reads "Tu oficio: Médico", and when the host starts the run the client's player is a Médico

#### Scenario: One background a run
- **GIVEN** a client whose player is a Médico in a run
- **WHEN** that client asks to be a Músico
- **THEN** the host still holds Médico and the client is told so
