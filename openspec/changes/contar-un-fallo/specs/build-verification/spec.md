## ADDED Requirements

### Requirement: What a failed run leaves behind
The exported game SHALL write to its log, line by line and at once, the version, the language and the computer as it opens; each screen, island and crossing; how the run stands once a minute; and a last line as it closes. An error of the engine SHALL name the line of ours that caused it. The log SHALL hold no name and no address that the game wrote.

#### Scenario: Killed in the middle of a run
- **GIVEN** the program out of the zip, in a solo run
- **WHEN** it is killed
- **THEN** its log ends with a line that names the run's seed and its island, and the next launch's report holds it

#### Scenario: The copy says how to tell
- **WHEN** LEAME.txt is read
- **THEN** it names "Contar un fallo" and, for a game that does not open, the folder of the log
