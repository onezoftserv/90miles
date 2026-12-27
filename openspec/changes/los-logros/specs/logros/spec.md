## Purpose

What the player has done, over every run, that deserves a name: the game's own list, the same in every copy, with or without a store.

## ADDED Requirements

### Requirement: The logros
The game SHALL have a list of logros, each a file of its own with an id that never changes, a name, what it asks, what the player says once it is won, its picture, its place in the list and what it reads in the profile. The list SHALL be the one of "What each logro asks". Every one SHALL be possible for exactly 1 player, offline, and none SHALL ask for a second player, a store, a purchase or one given date of the calendar. A logro SHALL give nothing: no points, no level, no keepsake, no thing to carry and no easier or harder run, and nothing in the game opens by it. None SHALL be given for a death, nor name the secret cay. A logro is added by adding its file. The files SHALL be checked when the content is: an id already taken, a text missing in a language or longer than its limit, a count, a creature's tag, an oficio, a companion or a cay that does not exist, a goal below 1 or above what can be reached, and a logro that waits for one that is not there or that waits in turn SHALL each be an error that names the file.

#### Scenario: Solo, all of it alone
- **GIVEN** one offline player with no store
- **WHEN** the list is read
- **THEN** each of its logros has a way to be won in runs of one player

#### Scenario: Solo, nothing in return
- **GIVEN** one offline player who wins a logro at the end of a run
- **WHEN** the next run starts
- **THEN** it starts as it would have without it

#### Scenario: One more
- **WHEN** a logro's file is added to the folder
- **THEN** it shows in the list, is checked from the profile and is told on the summary, with no script changed

### Requirement: What each logro asks
The first list SHALL be these 27, in this order. Each reads what the profile already keeps ("What a run leaves counted", "What has been seen", "Endings seen" and the others that keep something at a run's end), so what counts for a party counts here for everybody aboard it, those who joined halfway and those who died before the landing among them, where the count itself does so.

| Id | Won with |
| --- | --- |
| `first_run` | 1 run counted, landed or not (one given up counts from the second island on, as everywhere) |
| `by_raft` | 3 crossings by raft |
| `last_island` | the last island of a journey reached |
| `landing` | 1 landing |
| `companion` | 1 companion ashore at the end |
| `favours` | 5 favours finished, each a different one; telling Yunior about his uncle, or keeping it from him, is no favour |
| `shark` | 1 shark killed by the party |
| `driven_off` | El Tigre or El Viejo driven off and not killed later in that run |
| `dolphins`, `turtle`, `almendron` | 1 crossing of each |
| `no_animal` | 1 landing that the player lived through with no animal killed nor caught for its meat by the party |
| `stamp` | 1 stamp of a medida (any `landed_with_*`); a landing that earns none, as El encargo without its box, does not give it |
| `scenes` | 2 of these: the wedding (staying or drinking to it), the dominoes night until dawn, the line at the well (any of its choices), the radio contest (calling) |
| `every_cay` | each of the nine cays of the journey, whatever variant |
| `ways_off` | 8 of the ways off of "Lo visto" used |
| `never_caught` | 3 landings that the player lived through with nobody of the party ever caught |
| `endings` | 4 of the endings read |
| `neighbours` | 5 neighbours at sea met, each a different one, answered or let by |
| `dailies` | dailies of 10 dates that ended with a number, in any way but giving up; the lone trip and the party's of one date are one; one finished another day, or joined halfway, counts |
| `album` | 40 creatures of the album seen |
| `runs` | 15 runs counted |
| `every_oficio` | 1 landing with each of the seven oficios |
| `landings` | 10 landings |
| `every_companion` | 9 of the ten companions ashore, whichever, over the runs |
| `stood_up` | 1 time up again after going down, with help or alone |
| `caught` | 1 capture by the coast guard |

The numbers and the lists of names SHALL be data in each logro's file and SHALL not follow the content: a cay, a creature, an ending, a favour or a neighbour added later moves no goal. How many there are SHALL be the number of files this copy has, never a number written in a text: a release that cannot count the dailies, the medidas or the neighbours yet goes without those files.

#### Scenario: Solo, the third crossing
- **GIVEN** one offline player whose profile has two crossings by raft
- **WHEN** a run with one more ends
- **THEN** `by_raft` is won

#### Scenario: Solo, the knot without the crossings
- **GIVEN** one offline player whose *Nudo del pescador* opened by Ramón's photo, with one crossing by raft
- **WHEN** Recuerdos opens
- **THEN** the keepsake is open and `by_raft` is not won, at 1 of 3

#### Scenario: Solo, the same favour five times
- **GIVEN** one offline player who has brought the tourist his coconut in five runs and finished no other favour
- **WHEN** the logros are checked
- **THEN** `favours` stands at 1 of 5

#### Scenario: Solo, the box that did not arrive
- **GIVEN** one offline player who lands with El encargo in force and without its box, their first medida
- **WHEN** the run ends
- **THEN** there is no stamp and `stamp` is not won

#### Scenario: Solo, a letter is no neighbour
- **GIVEN** one offline player who in this run read a letter left by a neighbour and met none
- **WHEN** the run ends
- **THEN** `neighbours` stands where it was

#### Scenario: Solo, ten mornings of giving up
- **GIVEN** one offline player who started ten dailies and gave each one up
- **WHEN** the logros are checked
- **THEN** `dailies` stands at 0 of 10

#### Scenario: A friend's machete
- **GIVEN** a party of two in which one killed a crab
- **WHEN** the run lands with both alive
- **THEN** neither wins `no_animal` by it, and what it asks had said "nadie de tu viaje"

#### Scenario: A creature more
- **GIVEN** a profile that has won `album` with 40 creatures seen
- **WHEN** a release adds one to the album
- **THEN** the logro is as it was, and asks for 40 of whoever has not won it

### Requirement: When a logro is won
Each install SHALL check its own player's logros from its profile and from nothing else, at three moments: at the end of a run that counts, once everything the run leaves is written, the ending read among it; when a run that goes on without the player is counted for them ("A run that goes on without its player"), and when one is given up and counted; and each time the title shows. A logro whose question the profile answers SHALL be won there and then, kept, and never taken back, not even when what it read goes down or its rule changes in a later release. It is won once: a run counted twice, two copies of the game on one profile and a profile that falls back to an older copy SHALL give each logro at most one place in the list. A run that does not count for the profile gives none at its end; what it does leave (a creature seen) is found at the title. Tests, bots and recordings SHALL check only the profile they are given. The same with exactly 1 player, offline.

#### Scenario: Solo, the ending read tonight
- **GIVEN** one offline player who has read three endings
- **WHEN** a run lands with a fourth and its scene ends
- **THEN** `endings` is won on that run's summary, and not one run later

#### Scenario: Solo, the first day of v2
- **GIVEN** one offline player whose profile comes from v1 with 20 runs and 4 landings
- **WHEN** the title shows for the first time
- **THEN** what that profile answers is won, no run having been played

#### Scenario: Solo, the fortieth creature in a clave
- **GIVEN** one offline player with 39 creatures seen, in a run that does not count
- **WHEN** they see one more, end the run and go back to the title
- **THEN** the summary says nothing of it, and `album` is won as the title shows

#### Scenario: Solo, the fortieth creature and a run left for later
- **GIVEN** one offline player with 39 creatures seen who sees another and leaves the run for another day
- **WHEN** the title shows
- **THEN** `album` is won and the badge says so, and the summary of that run, when it ends, does not tell it again

#### Scenario: The line dropped
- **GIVEN** a guest on island 4 whose third crossing by raft was in this run, and whose line to the host is lost
- **WHEN** they do not go back and their summary shows
- **THEN** `by_raft` is won there; and had they gone back, the run's own end would have told it once

#### Scenario: Solo, a rule that changed
- **GIVEN** a profile that won `never_caught` with 3 landings
- **WHEN** a later release asks for 5
- **THEN** it is still won

### Requirement: A logro on the summary
Among what a run won ("What the run won") the summary SHALL tell each logro that the run's end gave. When a prize already there tells the same thing (the keepsake that the same feat opens; the new way off, for the three rides and the eighth; the first time at a cay, for the last island and the ninth; the first landing with an oficio, for the seventh; the new ending, for the fourth; the stamp of a medida, for the first), the logro's name SHALL go on that prize, «Logro: Por algo se empieza.» / "Achievement: You Gotta Start Somewhere.", at the right of its title where both fit in the row and under its words where they do not; a prize may carry several, in the order of the list, «Logros: Botella con aletas y De to' menos avión.». With two prizes of one kind the first carries it. Any other logro SHALL have a plate of its own after all the other prizes, in the order of the list: its picture, «Logro nuevo: Los quince.» / "New achievement: Sweet Fifteen." and what the player says of it. They SHALL come out one by one with the sound of a small prize, as the rest do, and all at once with "Reducir destellos"; the one that completes the list SHALL be heard as the big one, on its own plate or on another prize. A logro carried by the prize of a landing that the player did not live to see changes nothing in that prize. A logro won at the title SHALL have no plate, on that screen or on a later summary. In a party each reads their own.

#### Scenario: Solo, a first run that drowned
- **GIVEN** one offline player with a new profile
- **WHEN** their first run ends on island 2
- **THEN** the prize "Recuerdo nuevo: Foto de la familia." carries "Logro: Por algo se empieza.", and there is no second prize for it

#### Scenario: Solo, the first dolphins and the eighth way
- **GIVEN** one offline player who has left the cays seven ways, none behind the dolphins
- **WHEN** a run in which they rode the dolphins ends
- **THEN** the prize "Otra manera de salir: detrás de los delfines." carries "Logros: Botella con aletas y De to' menos avión."

#### Scenario: Solo, the fifteenth run
- **GIVEN** one offline player with 14 runs
- **WHEN** the next one ends
- **THEN** after the other prizes there is a plate with "Logro nuevo: Los quince." and "Quince. En cualquier casa eso lleva fotos y un vestido alquilao."

#### Scenario: Solo, the knot came first
- **GIVEN** one offline player whose *Nudo del pescador* was already open
- **WHEN** a run brings their third crossing by raft
- **THEN** `by_raft` has a plate of its own

#### Scenario: One dead before the shore
- **GIVEN** a party of four with new profiles, one of whom died at sea before the other three landed
- **WHEN** each reads their own summary
- **THEN** the keepsake of the first landing carries "Logro: Tocar tierra." on all four, and nothing on the dead player's says that they arrived

#### Scenario: The bag changed on the page
- **GIVEN** a summary whose keepsake prize carries a logro's name
- **WHEN** the player opens Recuerdos, puts that keepsake in the bag and comes back
- **THEN** the prize says that it is packed and still carries the name

### Requirement: The side of the logros
The Recuerdos page SHALL have one more side, "Logros" / "Achievements", behind a button of its own beside the others at its foot. At the left it SHALL list every logro in the list's own order, each with its picture and its name, and one that is begun with how far it is ("7 de 10"); at the right the focused one: its large picture, a postage stamp in a thin dark frame and with no paper corners over it, its name, what it asks and, once won, what the player says of it, or before that how far it is («Vas por 7 de 10.») and, for the oficios and the companions, which ones count already («Van: Marisol, Tania.»), never which are missing. A logro not won SHALL be a paler row with its picture as a dark shape, still able to take the focus; pressing it opens nothing and is heard as a refusal, as on the other sides. The foot SHALL say how many of how many, and that they are for nothing. The side SHALL open with the focus on the first one with news, else on the first one named and not won, else on the first. With "Letra grande", with a pad, with keys, with a mouse and with a finger, where a touch on a row only shows its words, it SHALL work as "The page of what has been seen" does, and all the buttons of the foot SHALL stay whole and in reach on a phone. The same with exactly 1 player, offline; nobody sees another's.

#### Scenario: Solo, a new profile
- **GIVEN** one offline player who has not played yet
- **WHEN** they open Recuerdos and then "Logros"
- **THEN** the focus is on "Por algo se empieza", it reads "Termina un viaje, como sea. Abandonarlo en la primera isla no cuenta.", and the foot says 0 of 27

#### Scenario: Solo, seven landings
- **GIVEN** one offline player with 7 landings
- **WHEN** they focus "Voy y vengo"
- **THEN** its row reads "7 de 10" and its words "Llega diez veces." and "Vas por 7 de 10."

#### Scenario: Solo, on a phone
- **GIVEN** one offline player on a phone
- **WHEN** the side is open
- **THEN** every row is at least 32 px high, the five buttons of the foot are on the screen, and a touch on a row shows its words and does nothing else

### Requirement: What a logro says before it is won
A logro SHALL show its name and what it asks from the start, but for two kinds. One that comes after another SHALL be a row "¿?" that says which comes first (`Primero: «Tocar tierra».`) until that one is won: `landings`, `every_oficio`, `endings`, `never_caught`, `no_animal` and `stamp` after `landing`; `runs`, `dailies` and `neighbours` after `first_run`; `every_companion` after `companion`. One that would tell what the player has not met yet, or that nobody should go looking for, SHALL be a row "¿?" with a hint in its place until it is won: `dolphins`, `turtle`, `almendron`, `driven_off`, `scenes`, `stood_up` and `caught`. A row "¿?" SHALL show neither its name, nor what it asks, nor how far it is, nor the shape of its picture. The two that ask for something to go wrong, `stood_up` and `caught`, SHALL be the last of the list. No logro SHALL be named as the closest thing to win, nor on the title, nor in the libreta.

#### Scenario: Solo, a way nobody told them
- **GIVEN** one offline player who has never left behind the dolphins
- **WHEN** they focus the row of `dolphins`
- **THEN** it reads "¿?" and "Se cruza detrás de quien nada mejor que tú."

#### Scenario: Solo, one after the other
- **GIVEN** one offline player who has never landed
- **WHEN** they focus the row of `landings`
- **THEN** it reads "¿?" and "Primero: «Tocar tierra»."

#### Scenario: Solo, nobody is sent to be caught
- **GIVEN** one offline player with every other thing won and never caught
- **WHEN** a summary and the title say what is closest to win
- **THEN** neither names `caught`

### Requirement: The logros wait with a badge
A logro just won SHALL carry the badge of "What was won waits with a badge" until its side has been shown, across sessions: on its row, on the button that turns to its side, and on "Recuerdos" in the title and in the summary. When some of what waits was found at the title and not told by a summary, the side SHALL open with «Lo de antes también 'taba apuntao. ¡Y apareció el papel!» at its foot, and with its usual words the next time.

#### Scenario: Solo, eleven from before
- **GIVEN** one offline player whose v1 profile answers eleven of them
- **WHEN** the title shows, and they open Recuerdos and then "Logros"
- **THEN** the title has the badge and nothing else is said there; the side opens on the first of the eleven, each with its badge, with the words about the paperwork; and the next time there are no badges and the foot says 11 of 27

#### Scenario: A window closed on a cut run
- **GIVEN** a guest whose third crossing by raft was in this run, who is counted as they leave it and closes the window before any summary shows
- **WHEN** they open the game again
- **THEN** the title has the badge, the side marks `by_raft` as new, and its foot says that what was done before was written down

#### Scenario: Solo, told already
- **GIVEN** one offline player whose last summary told a logro
- **WHEN** they open the side
- **THEN** that row has the badge and the foot says how many of how many

### Requirement: The logros in the profile
The profile SHALL keep the ids won, in the order they were won, the ones not looked at yet and which of these no summary showed, in a section of their own that copies without logros carry through untouched. The profile's version SHALL not go up for them. Two copies of the game on one profile SHALL put theirs together: what either won is won, and what either looked at has been looked at. At most 128 ids are read, each once; one whose file this copy does not have is kept, is not shown and is not counted.

#### Scenario: Solo, back to v1 and forth
- **GIVEN** a profile with nine logros won
- **WHEN** a copy of v1 plays a run on it and v2 opens it again
- **THEN** the nine are there

#### Scenario: Two windows
- **GIVEN** two copies of the game on one computer, each ending a run that wins a different logro
- **WHEN** both have saved
- **THEN** the profile has both, each once; and had both runs brought the same one, each summary may tell it and the profile has it once

#### Scenario: Solo, from a newer copy
- **GIVEN** a profile with an id that this copy has no file for
- **WHEN** the side opens and the profile is saved
- **THEN** no row shows it, the total does not count it, and it is still in the file
