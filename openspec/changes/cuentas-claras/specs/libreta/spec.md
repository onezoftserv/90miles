## ADDED Requirements

### Requirement: A note says who it is about
Every line of a person's `*_libreta.tres` pools SHALL say who it is about by itself, in Spanish and in English: by their name, or by words that introduce somebody whose name the player does not know yet. A player reads it on the summary, or on the next run's sandbar, away from the person. `test_cuentas_claras.gd` lists the lines that introduce, with the words that do it.

#### Scenario: Solo, read after the run
- **GIVEN** a 1-player offline run in which the player met Marisol
- **WHEN** the summary shows its libreta
- **THEN** the line about her begins "Marisol no nada"

#### Scenario: A line added without a name
- **GIVEN** a new line in a person's pool that neither names nor introduces them
- **WHEN** the test suite runs
- **THEN** it fails and names the line
