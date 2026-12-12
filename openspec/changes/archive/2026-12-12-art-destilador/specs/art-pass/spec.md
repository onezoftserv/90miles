## ADDED Requirements

### Requirement: The solar still is drawn from frames
The solar still SHALL be drawn from a sheet of its own, built from a hand source by the structure builder and rimmed in the structures' dark outline tone, with one still 16x13 frame per look: `empty`, `one` and `two` by the cups waiting in it (any more than two show `two`), and `empty_drip` and `one_drip` while it counts sun with room for a cup. The frame stands on the still's ground line on whole pixels, where its old drawing stood. Drawing never changes the still's cups or its count of sun, and the same holds with exactly 1 player, offline.

#### Scenario: A still through a sunny day
- **GIVEN** a still set in the sun with no cups
- **WHEN** it counts sun, holds one cup and counts on, then holds two
- **THEN** it draws `empty_drip`, `one_drip` and `two`, each a frame of its own sheet

#### Scenario: Night over a still with a cup in it
- **GIVEN** a still holding one cup
- **WHEN** the night comes and it stops counting
- **THEN** it draws `one`

#### Scenario: A solo player's still
- **GIVEN** a single offline player's still that has counted 160 s of sun
- **WHEN** it is drawn
- **THEN** it draws `one_drip` from its sheet, and its cups and its count of sun are what they were
