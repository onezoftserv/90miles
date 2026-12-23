## ADDED Requirements

### Requirement: The arrows stay in the row
In every menu window, left and right SHALL move the focus to the control drawn beside it in the same row, if there is one, with the arrows and with a gamepad's cross. In "Cambiar teclas" up and down SHALL go along the column of keys or of gamepad buttons.

#### Scenario: The row under the volume
- **GIVEN** exactly 1 player, offline, in Ajustes with "Sonido" focused
- **WHEN** they press right, and then left twice
- **THEN** the focus goes to "Contar un fallo", back to "Sonido" and to "Comodidad"

#### Scenario: Music softer and louder
- **GIVEN** 1 player in the "Sonido" window with the "+" of "Música" focused
- **WHEN** they press left
- **THEN** the focus is on the "-" of "Música"

#### Scenario: A key and its button
- **GIVEN** 1 player in "Cambiar teclas" with the key of "Correr" focused
- **WHEN** they press right, and then down
- **THEN** the focus goes to the gamepad button of "Correr", and then to the button of "Agacharse, bucear"

### Requirement: A list goes where its highlight goes
In the libreta left and right SHALL bring the note they light into view, so that Enter never changes one the player does not see. Changing a note, or anything written anew on the page meanwhile, SHALL leave the page and the lit note where they are. A list that scrolls to its end SHALL show its last row whole, with the tails of its letters.

#### Scenario: The notes at the foot of the page
- **GIVEN** exactly 1 player, offline, whose libreta holds notes and does not fit its page
- **WHEN** they open it and press right
- **THEN** the page scrolls to the first note, which is lit

#### Scenario: A note ticked with the keyboard
- **GIVEN** exactly 1 player, offline, with the last note of a long page lit
- **WHEN** they press Enter
- **THEN** the page stays where it is, and the note is lit and shows its tick

#### Scenario: The end of the summary
- **GIVEN** a solo run that ended, with a libreta longer than the list
- **WHEN** the player scrolls the summary to its end
- **THEN** a "g" in the last row has its tail

### Requirement: The invitation copied last
The lobby's button SHALL say "Copiada" only until the host comes back from "Desde otra casa", where the other invitation may have been copied over the first.

#### Scenario: Both invitations
- **GIVEN** a host alone in the lobby who pressed "Copiar invitación"
- **WHEN** they open "Desde otra casa", copy the invitation there and come back
- **THEN** the lobby's button reads "Copiar invitación"

## MODIFIED Requirements

### Requirement: Telling us of a fault
Ajustes SHALL offer "Contar un fallo", from the title and from the run menu. It opens a window with one text, whole and readable: a line for the player's own words, the version, how the run last stood, and the log of this session, of the last one that crashed, if any, and, with no run in this one, of the last that had it. It SHALL be short enough to paste as one comment (16000 letters). "Copiar" SHALL put it on the clipboard. The game SHALL send nothing by itself.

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

#### Scenario: Played, closed, and told afterwards
- **GIVEN** a solo run left with "Guardar y salir", and the game closed
- **WHEN** the player opens the game again and then "Contar un fallo"
- **THEN** the text says how that run stood on top, and holds its log under "LA ÚLTIMA VEZ QUE JUGASTE"

#### Scenario: A long evening
- **GIVEN** 1 player who has played for 3 hours
- **WHEN** they open "Contar un fallo"
- **THEN** the text is under 16000 letters, with the first lines and the last ones of the log
