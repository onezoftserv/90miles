## ADDED Requirements

### Requirement: Telling us of a fault
Ajustes SHALL offer "Contar un fallo", from the title and from the run menu. It opens a window with one text, whole and readable: a line for the player's own words, the game's version, how the run last stood, and the log of this session and of the last one that crashed, if any. It SHALL be short enough to paste whole as one comment (16000 letters). "Copiar" SHALL put it on the clipboard. The game SHALL send nothing by itself.

#### Scenario: From a run that is stuck
- **GIVEN** exactly 1 player, offline, in a run that will not go on
- **WHEN** they open the run menu, Ajustes and "Contar un fallo", and press "Copiar"
- **THEN** the clipboard holds the version, the run's seed, the island, the day and the hour, and the window says where to paste it

#### Scenario: From the title after a crash
- **GIVEN** a solo run on the second island when the program died
- **WHEN** the player opens the game again and then "Contar un fallo"
- **THEN** the text holds the log of the session that died, with its seed and its island, before this session's

#### Scenario: The crash was not the last time
- **GIVEN** a solo run that died, and a session after it that closed by itself
- **WHEN** the player opens the game again and then "Contar un fallo"
- **THEN** the text still holds the log of the session that died

#### Scenario: A long evening
- **GIVEN** 1 player who has played for 3 hours
- **WHEN** they open "Contar un fallo"
- **THEN** the text is under 16000 letters, with the first lines and the last ones of the log

### Requirement: The report as a file
The window SHALL offer "Guardar en un archivo", which writes the text as a file, with the solo run left halfway if there is one, and opens its folder. On a phone it is not offered.

#### Scenario: A file
- **GIVEN** 1 player with a solo run left halfway
- **WHEN** they press "Guardar en un archivo"
- **THEN** a text file with the report and the run is in the game's folder, the folder opens, and the window names the file

#### Scenario: The disk refuses
- **WHEN** the file cannot be written
- **THEN** the window says so and "Copiar" still works

### Requirement: No name and no address in the report
The text SHALL hold no player's name, no internet address, no player id and no user name of the computer, whoever wrote the line they were in.

#### Scenario: An error that names a file
- **GIVEN** a player called Yunisleidy, with 2 friends in the party, on a computer whose user is "maria"
- **WHEN** the log holds `C:/Users/maria/AppData/...`, `192.168.1.20:7777` and a friend's name
- **THEN** none of the three is in the text, and the rest of each line is

#### Scenario: A name that is also one of our words
- **GIVEN** a player called Caridad on the lighthouse key, whose id is `lighthouse_caridad_5`
- **WHEN** they open "Contar un fallo"
- **THEN** the lines the game wrote about the run keep their ids whole, and the run in the file opens again

### Requirement: The title after a crash
When the session before this one did not close by itself, the title SHALL say so once, with where to tell it, and never again in that launch.

#### Scenario: After a crash
- **GIVEN** 1 player whose game died in the middle of a run
- **WHEN** the title shows
- **THEN** a line says that the game closed suddenly last time and names Ajustes and "Contar un fallo", and going to Ajustes and back does not bring it again

#### Scenario: After closing the window
- **GIVEN** a player who closed the game by the window's X in the middle of a run
- **WHEN** the title shows
- **THEN** it says nothing of it
