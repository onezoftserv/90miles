## MODIFIED Requirements

### Requirement: No name and no address in the report
The text SHALL hold no player's name, no internet address, no player id, nothing this install proves who it is with (its key) and no user name of the computer, whoever wrote the line they were in.

#### Scenario: An error that names a file
- **GIVEN** a player called Yunisleidy, with 2 friends in the party, on a computer whose user is "maria"
- **WHEN** the log holds `C:/Users/maria/AppData/...`, `192.168.1.20:7777` and a friend's name
- **THEN** none of the three is in the text, and the rest of each line is

#### Scenario: A name that is also one of our words
- **GIVEN** a player called Caridad on the lighthouse key, whose id is `lighthouse_caridad_5`
- **WHEN** they open "Contar un fallo"
- **THEN** the lines the game wrote about the run keep their ids whole, and the run in the file opens again

#### Scenario: Solo, a line with the key in it
- **GIVEN** exactly 1 player, offline, whose log has a line with the 64 letters of the install's key
- **WHEN** they open "Contar un fallo"
- **THEN** the line is in the text and the key is not
