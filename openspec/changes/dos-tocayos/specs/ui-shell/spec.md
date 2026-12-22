## ADDED Requirements

### Requirement: What a client's lobby has selected
A client's lobby SHALL open with its trade button selected, so a second press of the button that connected them does not leave the lobby. The host's opens on "Empezar viaje", and a lobby that is still opening on "Salir". Solo never shows the lobby.

#### Scenario: One press too many
- **GIVEN** a friend who typed the host's address and pressed Enter twice
- **WHEN** the lobby opens before the second press
- **THEN** their trade window opens and they are still aboard
