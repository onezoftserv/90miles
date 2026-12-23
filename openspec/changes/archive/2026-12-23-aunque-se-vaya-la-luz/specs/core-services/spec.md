## MODIFIED Requirements

### Requirement: The solo run kept in a file
The game SHALL keep the solo run being played in one file beside the profile, at least every 3 seconds of play and at once when health is lost, a last stand begins, the player is caught or an island is reached. A run that is abandoned SHALL take its file with it at once. A run that ends SHALL be in the profile before its file goes: the file goes when the summary is left, and stays if the profile can't be saved, until a new run begins here. A profile that could not be saved SHALL be saved once more when the summary is left, for every player, whether or not the run has a file. Nothing is written to it after the end. A kept run whose end the profile's log already has SHALL be neither offered nor gone on with, and its file goes. A co-op run has its own file, by the same rules (coop-networking "The party's run kept by its host"). A run that another copy of the game is playing SHALL be neither offered nor written over.

#### Scenario: The program dies
- **GIVEN** a solo run, offline, with exactly 1 player, on its third island
- **WHEN** the program is killed and opened again
- **THEN** the title offers the run, on its third island

#### Scenario: A death
- **GIVEN** a solo run with exactly 1 player
- **WHEN** the player dies
- **THEN** no run is offered on the title

#### Scenario: The power goes at the summary
- **GIVEN** a solo player, offline, who has just died, with the summary up
- **WHEN** the computer loses power before the profile is on the disk
- **THEN** the title offers the run as it was last kept
- **WHEN** it loses power after the profile is on the disk
- **THEN** no run is offered, and the run is counted once

#### Scenario: No room on the disk
- **GIVEN** a solo player, offline, who dies with a disk so full that the profile can't be saved
- **WHEN** they leave the summary
- **THEN** the title offers the run as it was last kept
- **WHEN** they make room first and then leave it
- **THEN** the run is in the profile, once, also if the disk was full before the run began and it was never kept

## ADDED Requirements

### Requirement: No kept run is lost unasked
A new run, solo or hosted, SHALL ask "¿Empezar otro viaje?" before it takes the place of a kept one: also while it is not clear yet whether another window plays that one, as in the seconds after a crash, and when the run turns up while the oficio is being picked. A yes SHALL count only for that run as it was last saved. A new run that asked nothing ("Otra vez", a rematch) SHALL never be written over a run that another window or an earlier launch kept; it takes the place of the one that has just ended here, also if that one's end could not be saved.

#### Scenario: Right after a crash, solo
- **GIVEN** a solo player, offline, whose game died 3 s ago in the middle of a run
- **WHEN** they open it again and pick "Jugar solo"
- **THEN** the game asks "¿Empezar otro viaje?", and after "Cancelar" the title offers the run within seconds

#### Scenario: Another window left it
- **GIVEN** two windows on the title, and a run played in one of them and left for later
- **WHEN** the player picks "Jugar solo" in the other
- **THEN** the game asks "¿Empezar otro viaje?"

#### Scenario: Played on after the yes
- **GIVEN** a player who answered "Empezar" and is picking an oficio
- **WHEN** the run asked about is played on in another window and left for later
- **THEN** the game asks again before the new run begins

#### Scenario: Again from the summary
- **GIVEN** a solo summary on the screen, and a run that another window began and left for later meanwhile
- **WHEN** the player picks "Otra vez"
- **THEN** a new run begins, and the other window's run stays in the file

#### Scenario: Hosting right after a crash
- **GIVEN** a host whose game died 3 s ago in the middle of a co-op run
- **WHEN** they open it again and pick "Hospedar partida"
- **THEN** the game asks "¿Empezar otro viaje?"

### Requirement: A new run waits for its file
A new run whose file another run still has SHALL be kept from the moment the file is free, as if it had been from its start, and "Guardar y salir" SHALL not be offered before that. The title SHALL take back its offer of a run that is over or is being played in another window.

#### Scenario: Yes at once
- **GIVEN** a solo player, offline, whose game died 3 s ago in the middle of a run
- **WHEN** they pick "Jugar solo", answer "Empezar" and play for 15 s
- **THEN** the new run is in the file

#### Scenario: Another window plays it
- **GIVEN** a solo run being played in another window
- **WHEN** the player picks "Jugar solo" here and an oficio
- **THEN** the run begins here, and the other window's run stays in the file
- **WHEN** that run ends and its summary is left
- **THEN** the run played here is in the file, on the island it is on

#### Scenario: The run on offer is gone
- **GIVEN** a title that offers a run, and the same run gone on with and ended in another window
- **WHEN** the player picks "Jugar solo"
- **THEN** nothing is asked, and the offer is no longer there
