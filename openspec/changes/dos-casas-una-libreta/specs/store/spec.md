## ADDED Requirements

### Requirement: The libreta kept on Steam
The copy of the game made for Steam SHALL keep a copy of the player's profile with their Steam account and join it with the one on the computer ("Two libretas put together"), so that the player finds the same libreta on every computer where that account plays. The profile on the computer SHALL be written by the game alone and never replaced by anything Steam brings; it SHALL be saved first and the copy after. The copy SHALL be read once, as the game opens, before the title, and written once it is joined, when a run's end has been saved and as the game closes, and only when it would not say the same already. When a join brings runs, the title SHALL say so once, where the goal stands, until it is left:

| | Español | English |
| --- | --- | --- |
| Several | Llegaron 8 viajes de tu otra computadora. Cruzaron más rápido que tú. | 8 runs came in from your other computer. They crossed faster than you did. |
| One | Llegó un viaje de tu otra computadora. Cruzó más rápido que tú. | A run came in from your other computer. It crossed faster than you did. |

These SHALL never leave the computer: a run left halfway, the settings, the player's id and key, what they look like, whose store accounts are known, and the player's part of a friend's run, which holds that friend's name. With Steam closed, with the player's cloud turned off, with no answer, or in a copy with no Steam, nothing SHALL be read or written and nothing said; the next start tries again. Only an account that the profile knows as its owner's SHALL be used ("Another account of the store"). Tests, bots and recordings SHALL reach none. It is for exactly 1 player, and in a party each copy keeps its own player's.

#### Scenario: Solo, a new laptop
- **GIVEN** one player with 14 runs on the desktop, and a laptop where the game has never been opened
- **WHEN** they open it there with the same Steam account
- **THEN** Recuerdos has everything, the title says that 14 runs came in, and nothing was asked

#### Scenario: Solo, Steam's own window
- **GIVEN** one player who played on both computers with no internet, and whom Steam asks which file to keep
- **WHEN** they pick either one and then open the game on each computer
- **THEN** both have every run

#### Scenario: Solo, the light goes
- **GIVEN** one player whose computer loses power right after a run's end was saved
- **WHEN** they open the game again
- **THEN** the run is in the libreta here, and goes in the copy at that start

#### Scenario: Solo, opened and closed
- **GIVEN** one player whose two computers say the same
- **WHEN** they open the game, look at Recuerdos and close it
- **THEN** the copy was not written

#### Scenario: Solo, the cloud turned off
- **GIVEN** one player who turned Steam's cloud off for this game
- **WHEN** they play
- **THEN** Steam is given nothing, and the game is the same in everything else

#### Scenario: Solo, a friend's run
- **GIVEN** one player who was cut off from the run that Papo hosts
- **WHEN** the copy is written
- **THEN** it has neither Papo's name nor that run

### Requirement: Two libretas that never met
When the copy on Steam and the profile here share no computer and no past, and both hold runs, or when the profile here is gone and the copy says that this computer had one, the title SHALL ask before joining anything, with "Cancelar" and two answers:

| | Español | English | Focus |
| --- | --- | --- | --- |
| Never met | ¿Juntamos las dos libretas? | Put the two libretas together? | |
| Under it | Steam guarda otra libreta tuya, con 14 viajes. La de aquí tiene 6, y no se conocen. Las dos hablan mal de ti. | Steam has another libreta of yours, with 14 runs. This one has 6, and they've never met. They both gossip about you. | |
| First answer | Dejarlas aparte | Keep them apart | here |
| Second answer | Juntarlas | Put them together | |
| Gone from here | ¿Traemos la libreta? | Bring the libreta back? | |
| Under it | Aquí ya no está, pero Steam guardó una copia con 14 viajes. Lo escrito, escrito 'tá. | It's gone from here, but Steam kept a copy with 14 runs. What's written is written. | |
| First answer | Empezar de cero | Start from scratch | |
| Second answer | Traerla | Bring it back | here |

A single run SHALL read «un viaje» / "one run". "Juntarlas" SHALL join them with both pasts whole. "Dejarlas aparte" SHALL count as saying that this libreta is not that account's. "Traerla" SHALL bring everything back. "Empezar de cero" SHALL put the empty libreta in the place of the copy and leave the old one in a file beside the profile. "Cancelar" and Esc SHALL ask again at the next start. Until there is an answer nothing SHALL be joined, and the copy SHALL not be written. At most one question SHALL be asked a start, never in a run, in a lobby or over a first launch's own questions. A computer with no run ended and no libreta of its own in the copy SHALL be asked nothing. The same with exactly 1 player.

#### Scenario: Solo, v1 on both
- **GIVEN** one player with 14 runs of v1 on the desktop, already on Steam, and 6 others of v1 on the laptop
- **WHEN** they open the Steam copy on the laptop and pick "Juntarlas"
- **THEN** the laptop has 20 runs, and so does the desktop the next time it is opened, which asks nothing

#### Scenario: Solo, the libreta deleted
- **GIVEN** one player who deleted the profile to start again
- **WHEN** they open the Steam copy and pick "Empezar de cero"
- **THEN** there are no runs, here nor in the copy, and the old one is in a file beside the profile

#### Scenario: Solo, a question left standing
- **GIVEN** the question on the title, with "Dejarlas aparte" in focus
- **WHEN** the player presses Esc, plays a run that lands and closes the game
- **THEN** the run is in the libreta here, the copy on Steam is as it was, and the next start asks again
