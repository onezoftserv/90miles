# Spec Delta

## ADDED Requirements

### Requirement: Choosing a background
Ajustes SHALL have a row "Oficio: <name>" that opens a window listing every background file by its Spanish name, the saved one marked and focused. The focused background shows its description, its skill line, the recipes only it knows ("Sabe hacer: …") and its manía. Choosing one saves it with the install at once and closes the window; Esc or "Volver" closes it keeping the one it had. A fresh install plays the Pescador; a malformed saved value falls back to it. When a run starts, each peer's own player takes the background its install saved: the host checks that the sender owns the player and that the id names a background, keeps the first choice of the run and tells that peer. Inside a run the row is hidden, as the name is. A solo player chooses and plays the same way, offline, with nothing sent.

#### Scenario: Picking the Médico
- **GIVEN** a fresh install with Ajustes open
- **WHEN** the player presses "Oficio: Pescador", focuses "Médico" and presses it
- **THEN** the window showed "Sabe hacer: Suero casero" and the Médico's manía, the row now reads "Oficio: Médico", and the next solo run's player is a Médico

#### Scenario: One background a run
- **GIVEN** a client whose player is a Médico in a run
- **WHEN** that client asks to be a Músico
- **THEN** the host still holds Médico and the client is told so
