## ADDED Requirements

### Requirement: Tu pinta
Ajustes (on the title) and the lobby SHALL offer "Tu pinta", a window where a player picks their body (man or woman), skin (light, olive or dark) and hair (one of eight), sees their figure as it changes, and can go back to their seat's usual look. Each change SHALL be saved at once and kept across launches. A fresh install uses the seat's usual look. Inside a run the row is hidden. It works the same with exactly 1 player, offline.

#### Scenario: Picking a look for a solo run
- **GIVEN** one offline player in the title's Ajustes
- **WHEN** they open "Tu pinta", step the body and the hair, and start a solo run
- **THEN** their player is drawn with that body and hair

#### Scenario: Back to the usual look
- **GIVEN** a picked look
- **WHEN** the player presses "La de siempre"
- **THEN** the setting is empty and the seat's look is drawn

#### Scenario: Picking in the lobby
- **GIVEN** a client in a host's lobby
- **WHEN** it changes its look
- **THEN** the host keeps the new look for when the run starts
