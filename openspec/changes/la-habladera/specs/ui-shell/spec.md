## MODIFIED Requirements

### Requirement: Sound window
Ajustes SHALL open a "Sonido" window, from the title and inside a run, with "General" (the volume Ajustes also shows), "Música", "Ambiente", "Efectos" and "Voces", each 0 to 100 % in steps of 10. A step is saved and heard at once, on this computer only. A step button at its end is off and hands the focus to the other one of its row. Esc and "Volver" return to Ajustes.

#### Scenario: Quieter music
- **GIVEN** exactly 1 player on the title, offline
- **WHEN** they open Ajustes, "Sonido" and step "Música" down three times
- **THEN** the title's music is quieter at once, "General" is as it was, and the next launch keeps 70 %

#### Scenario: The same volume in both windows
- **WHEN** the player lowers "General" and goes back
- **THEN** Ajustes shows the new "Volumen"
