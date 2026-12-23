## ADDED Requirements

### Requirement: Taken home from the last crossing
On the summary of a run that a cutter ended (`devuelto`), the row of this peer's living player SHALL say how that could have been met with, as a death's row does ("What to do next time"): after "Pa' que no te pase otra vez: ", or after "Otra vez la misma piedra. A ver si con esto: " when their run before this one ended the same way; the first tip of the state `devuelto` of `death_tips.tres` they have not read, and once all were read the one read longest ago. The row still has no line about arriving. No other row says it.

#### Scenario: Solo, taken home three times
- **GIVEN** a 1-player offline profile and two tips for being taken home
- **WHEN** three runs in a row end that way
- **THEN** the first says to tie down, the second to paddle for the dark side, and the third to tie down again
- **AND** the second and the third open with "Otra vez la misma piedra. A ver si con esto: "

#### Scenario: Solo, arrived
- **GIVEN** a 1-player offline run
- **WHEN** its player lands
- **THEN** their row has no tip
