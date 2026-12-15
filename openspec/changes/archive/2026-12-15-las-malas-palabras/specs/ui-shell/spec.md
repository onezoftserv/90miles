## ADDED Requirements

### Requirement: Sin malas palabras
Ajustes SHALL offer a "Sin malas palabras" check box, off on a fresh install, saved at once and kept across launches, in the title's Ajustes and in the run menu's Ajustes. While it is on, every handwritten line and found text that has a clean variant SHALL show that variant on this install's screen; while it is off, the lines show as written. The setting is never synced and never changes the simulation. It works the same with exactly 1 player, offline.

#### Scenario: Off by default
- **GIVEN** a fresh install
- **WHEN** Ajustes opens
- **THEN** "Sin malas palabras" is not ticked and lines show as written

#### Scenario: Turned on in a solo run
- **GIVEN** one offline player in a solo run with "Sin malas palabras" ticked
- **WHEN** a line with a clean variant is shown
- **THEN** the clean variant is shown

#### Scenario: Switched from the run menu
- **GIVEN** a solo run with "Sin malas palabras" ticked
- **WHEN** the player unticks it in the run menu's Ajustes
- **THEN** the next line shows as written, and the choice is saved
