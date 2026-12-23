## ADDED Requirements

### Requirement: Large text at sea and between islands
With "Grande" the crossing's line, the call windows and the libreta's line on the dark screen between two islands SHALL be drawn with the same 16 px letters as the other words read in a run, in rows 16 px apart. The crossing's line takes at most 360 px and three rows, a call at most 240 px and four rows (the coast guard's own three), the libreta's line at most 600 px. No word is lost, in Spanish or in English, and the crossing's line stays clear of the meters and of the raft's window. With "Normal" the three read as before. Solo: the same.

#### Scenario: A danger at sea in large letters
- **GIVEN** "Grande" and 1 player on a crossing
- **WHEN** the line calls the squall
- **THEN** it reads in large letters in a window that holds it, under the crossing's bar

#### Scenario: Every line at sea fits
- **GIVEN** "Grande"
- **WHEN** any line the crossing can show is put on its row, in Spanish or in English
- **THEN** it takes at most three rows

#### Scenario: A shout in large letters
- **GIVEN** "Grande" and 1 player on an island
- **WHEN** the coast guard's squad calls the smoke
- **THEN** all its words read in large letters inside the view

#### Scenario: The page between two islands
- **GIVEN** "Grande" and 1 player who has just landed
- **WHEN** the libreta's line shows on the dark screen
- **THEN** its header and its words read in large letters, in the middle

#### Scenario: Back to normal at sea
- **GIVEN** 1 player on a crossing with "Grande"
- **WHEN** they pick "Normal"
- **THEN** the line reads in small letters again
