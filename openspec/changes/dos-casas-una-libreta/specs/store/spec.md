## ADDED Requirements

### Requirement: The libreta kept on Steam
The copy of the game made for Steam SHALL keep a copy of the player's profile with their Steam account and join it with the one on the computer ("Two libretas put together"), so that the player finds the same libreta on every computer where that account plays. The profile on the computer SHALL be written by the game alone and never replaced by anything Steam brings; it SHALL be saved first and the copy after. The copy SHALL be read once a start, before the title, and again after an answer or when the box in Ajustes is turned on; and written once it is joined, when a run's end has been saved and as the game closes, and only when it would not say the same already. A profile with no run ended SHALL write nothing where there is no copy. What is written SHALL be made from the profile as it is on the disk at that moment. When a join brings runs, the title SHALL say so once, where the goal stands, until it is left, the one exception to what "The goal on the title" puts there:

| | Español | English |
| --- | --- | --- |
| Several | Llegaron 8 viajes por Steam. Cruzaron más rápido que tú. | 8 runs came in over Steam. They crossed faster than you did. |
| One | Llegó un viaje por Steam. Cruzó más rápido que tú. | A run came in over Steam. It crossed faster than you did. |

These SHALL never leave the computer: a run left halfway, the settings, the player's id and secret, what they look like, the lists of whose store accounts are known, and the player's part of a friend's run, which holds that friend's name. With Steam closed, with the player's cloud turned off, with no answer, or in a copy with no Steam, nothing SHALL be read or written and nothing said; the next start tries again. Only an account that the profile knows as its owner's SHALL be used ("Another account of the store"). Tests, bots and recordings SHALL reach none. It is for exactly 1 player, and in a party each copy keeps its own player's.

#### Scenario: Solo, a new laptop
- **GIVEN** one player with 14 runs on the desktop, and a laptop where the game has never been opened
- **WHEN** they open it there with the same Steam account
- **THEN** Recuerdos has everything, the title says that 14 runs came in, and nothing was asked

#### Scenario: Solo, Steam's own window
- **GIVEN** one player who played on both computers with no internet, and whom Steam asks which file to keep
- **WHEN** they pick either one and then open the game on each computer
- **THEN** both have every run

#### Scenario: Solo, a run left halfway and the skill it taught
- **GIVEN** one player with a run on island 4 of the desktop, and a laptop that brings 6 runs and what they taught
- **WHEN** the two are joined on the desktop and the run lands
- **THEN** what the laptop's runs taught and what this one taught are both kept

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
- **THEN** it has neither Papo's name nor the player's part of that run; the row that the log has of it, as it stood, goes with the others

### Requirement: Two libretas that never met
When the copy on Steam and the profile here share no computer and no past, and both hold runs, or when the copy says that this computer had a profile that is no longer here, the title SHALL ask before joining anything, with "Cancelar" and two answers, the focus on the second:

| | Español | English |
| --- | --- | --- |
| Never met | ¿Juntamos las dos bitácoras? | Put the two logbooks together? |
| Under it | Steam guarda una tuya con 14 viajes. La de aquí tiene 6, y no se conocen: las dos hablan mal de ti. Si las juntas, no se deshace. Si no, la de aquí no sube a Steam: eso se cambia en Ajustes. | Steam has one of yours with 14 runs. The one here has 6, and they've never met: they both gossip about you. If you join them, there's no undoing it. If you don't, the one here stays off Steam: you can change that in Settings. |
| First answer | Juntarlas | Put them together |
| Second answer | Dejarlas aparte | Keep them apart |
| Gone from here | ¿Traemos la bitácora? | Bring the logbook back? |
| Under it | Aquí ya no está, pero Steam guardó una copia con 14 viajes. Lo escrito, escrito 'tá. Si empiezas de cero, esa copia se borra. | It's gone from here, but Steam kept a copy with 14 runs. What's written is written. If you start from scratch, that copy gets erased. |
| First answer | Empezar de cero | Start from scratch |
| Second answer | Traerla | Bring it back |

A single run SHALL read «un viaje» / "one run". "Juntarlas" SHALL join them with both pasts whole. "Dejarlas aparte" SHALL count as saying that what is here is not that account's: nothing of it goes to Steam until the box in Ajustes says otherwise. "Traerla" SHALL bring everything back, and keep what was played here since. "Empezar de cero" SHALL put the profile that is here, with a run in it or with none, in the place of the copy. Before an answer joins or replaces anything, both libretas SHALL be left in files beside the profile. "Cancelar" and Esc SHALL ask again at the next start, the same question even if runs were played in between. Until there is an answer nothing SHALL be joined, and the copy SHALL not be written. A start SHALL open at most one question by itself, over the title, deaf for its first 0.8 seconds, never in a run, in a lobby or on a first launch before the window of the name has closed. One that something else closed with no answer SHALL come back at the next title. A computer with no run ended, that the copy does not know, SHALL be asked nothing. The same with exactly 1 player.

#### Scenario: Solo, v1 on both
- **GIVEN** one player with 14 runs of v1 on the desktop, already on Steam, and 6 others of v1 on the laptop
- **WHEN** they open the Steam copy on the laptop and pick "Juntarlas"
- **THEN** the laptop has 20 runs, and so does the desktop the next time it is opened, which asks nothing

#### Scenario: Solo, the libreta deleted
- **GIVEN** one player who deleted the game's whole folder to start again
- **WHEN** they open the Steam copy, give a name and pick "Empezar de cero"
- **THEN** there are no runs, here nor in the copy, the old one is in a file beside the profile, and the next start asks nothing

#### Scenario: Solo, deleted and played before answering
- **GIVEN** the same player, who pressed Esc at the question and played a run
- **WHEN** they open the game again and pick "Traerla"
- **THEN** the 14 are back and the new one makes 15

#### Scenario: Solo, a question left standing
- **GIVEN** the question on the title, with "Dejarlas aparte" in focus
- **WHEN** the player presses Esc, plays a run that lands and closes the game
- **THEN** the run is in the libreta here, the copy on Steam is as it was, and the next start asks again
