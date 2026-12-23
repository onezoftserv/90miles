## ADDED Requirements

### Requirement: The day and its trip
Every day SHALL have a trip for one player, the same for everybody whose copy has the same series ("The series"): the same number, the same oficio ("The oficio the day deals"), a run of the daily kind that brings nothing ("What a run takes in"). The day SHALL turn at 07:00 UTC, worked out from the seconds of UTC and never from the calendar of where the player is. The number of a date's trip SHALL be the first 32 bits of SHA-256 over `diario|<year-month-day>|solo`, with 0 turned into 1, and no release SHALL change it for a date but one that raises the series. The daily SHALL open once the profile holds one finished run, however it ended. A clock that says a date from before the present series SHALL open no trip. The daily may hold the secret cay as any run, and nothing the game shows or copies of a result SHALL tell of it. It works with exactly 1 player, offline.

| UTC | The day | Its number alone |
| --- | --- | --- |
| 2027-03-14 06:59:59 | 2027-03-13 | 340210081 |
| 2027-03-14 07:00:00 | 2027-03-14 | 525700844 |
| 2028-02-29 12:00:00 | 2028-02-29 | 3207454487 |

#### Scenario: Solo, two houses
- **GIVEN** two offline players with the same series, one in Hialeah at nine at night and one in Madrid at three in the morning of the next date
- **WHEN** each starts the daily
- **THEN** both have the same date, the same oficio and the same islands

#### Scenario: Solo, a new player
- **GIVEN** one offline player who has never finished a run
- **WHEN** they look at the title
- **THEN** there is no daily to press, and after their first run ends, however it ends, there is

#### Scenario: Solo, a clock gone back
- **GIVEN** one offline player whose computer says 1 January 2019
- **WHEN** they open the daily's page
- **THEN** it says what date the clock says and to set it right, and no trip can be started

### Requirement: One try counts
The first trip a player starts on a date SHALL be the one that counts, and it is spent from the moment it stands: a death, a landing, giving up, closing the program or a blackout give no other. It can be put down and gone on with like any run; each time SHALL be one more sitting, and the result SHALL say how many. A trip gone on with after its day has turned, or in a copy with another series, SHALL keep its result and its place in the player's own days, marked as finished another day, or on another series when the day had not turned; one that began its sitting in its day and runs past the hour SHALL not be marked. Giving up SHALL write the result where the trip stood and count for the profile no more than giving up any run does. A trip that has ended SHALL never be gone on with, whatever files are put back. A trip under way whose file is no longer there SHALL be closed as given up at mile 0. Nothing is asked of anybody but this player's own computer, offline.

#### Scenario: Solo, three sittings
- **GIVEN** one offline player whose daily was closed by a blackout at sea and later left from the menu
- **WHEN** they go on with it a second time and die at mile 52, all on the same day
- **THEN** the result is mile 52, in 3 sittings, and not marked

#### Scenario: Solo, past the hour
- **GIVEN** one offline player who goes on with their daily at 06:30 UTC, in its day
- **WHEN** they land at 07:40 without having left
- **THEN** the result belongs to the day that has just turned and is not marked

#### Scenario: Solo, the next evening
- **GIVEN** the same player, who left the trip at 23:00 UTC
- **WHEN** they go on with it at 20:00 the next day and land
- **THEN** the landing is written on the day it was dealt for, marked as finished another day

#### Scenario: Solo, enough
- **GIVEN** one offline player at mile 20 in a counted daily
- **WHEN** they pick "Abandonar viaje" and confirm
- **THEN** the day says they gave up at mile 20, their Experiencia level is what it was, the islands reached are paid as in any run given up, and today's trip can only be repeated

#### Scenario: Solo, a file put back
- **GIVEN** one offline player who copied the trip's file aside, died, and copied it back
- **WHEN** they open the daily's page
- **THEN** it shows the result of the death and offers no trip to go on with

### Requirement: Again, for the love of it
Once a date's counted trip has ended, and not before, the player SHALL be able to play that date's trip again while the page shows it, and from the summary: the same number and the same oficio, a run of the repeated kind, that counts for nothing and changes no result. After a daily, counted or repeated, the summary SHALL offer «Repetir por amor al arte» / "Again, for the love of it" where other runs offer "Otra vez": the one exception to "Restart from the summary", and to the new number that "A fresh run starts clean" asks for. With exactly 1 player it starts at once, offline.

#### Scenario: Solo, once more from the summary
- **GIVEN** one offline player who has just died at mile 27 in the day's trip
- **WHEN** they pick "Repetir por amor al arte" and land
- **THEN** they walked the same islands with the same oficio, the summary says the trip does not count, and the day still says mile 27

#### Scenario: Solo, no rehearsal
- **GIVEN** one offline player whose counted trip is halfway
- **WHEN** they open the page
- **THEN** it offers to go on with it and not to repeat it

### Requirement: The result to share
The game SHALL make of a counted daily's result a text of up to four lines, in the player's language at the moment of copying, and put it on the clipboard when the player asks. The lines SHALL be: the game, the day's name, the date, alone, and the series; the result as a row ("How a trip is said in a row"), the oficio, the sittings when more than one and its mark if it has one; for whoever died, their name and what killed them in the summary's own words, and the line it showed, respecting "Sin malas palabras" as it is set then; and «¿Quién es el último?» / "Who's last in line?" It SHALL name no island and no secret, and SHALL carry no link. A repeated trip has no text.

| Spanish | English |
| --- | --- |
| `90 MILLAS · Lo que toca hoy, 13 de marzo · solo · serie 3` | `90 MILLAS · Today's ration, March 13 · solo · series 3` |
| `Milla 52, día 4 · Músico · en 3 tandas` | `Mile 52, day 4 · Músico (musician) · in 3 sittings` |
| `Papo: Murió (Tiburón de arrecife). «El tiburón tampoco tenía qué comer. En este mar nadie come completo.»` | `Papo: Died (Reef shark). "The shark had nothing to eat either. Out here nobody gets a full meal."` |
| `¿Quién es el último?` | `Who's last in line?` |

With one sitting the second line ends at the oficio; with one or more and finished another day it adds «terminado otro día» / "finished another day", or «terminado en otra serie» / "finished on another series".

#### Scenario: Solo, copied from the summary
- **GIVEN** one offline player named Papo, dead by a reef shark at mile 52 in three sittings
- **WHEN** they pick "Copiar resultado"
- **THEN** the clipboard holds those four lines and the button reads «Copiado» / "Copied"

#### Scenario: Solo, landed
- **GIVEN** one offline player who landed on day 6 with two companions in one sitting
- **WHEN** they copy the result
- **THEN** its second line is "Llegó, día 6, con 2 más · Músico" and there is no line about a death

#### Scenario: Solo, for the family group
- **GIVEN** one offline player who turns on "Sin malas palabras" after the trip has ended
- **WHEN** they copy the result from the page
- **THEN** the line one died with is its clean version

### Requirement: The day's words are kept back
The four words of a daily's number ("Four words for a run's number") SHALL not be shown, in the run menu nor on the summary, until its day has turned (the one exception to ui-shell "The words to give a friend"). The words of today's trips and of those of the next 90 days, alone and in a group, SHALL open nothing when typed as a clave, however they are written, with the line «Esa clave todavía no toca. Paciencia, que en colas tenemos experiencia.» / "That code isn't up yet. Patience: if there's one thing we know, it's waiting in line." It is the one exception to "What can be typed as a clave". The words of a day gone by SHALL open a clave like any other. The same with exactly 1 player, offline.

#### Scenario: Solo, tomorrow's trip
- **GIVEN** one offline player who worked out the four words of tomorrow's trip
- **WHEN** they write them in "Tengo una clave"
- **THEN** the window says that it is not its turn yet, and "Usar" is off

#### Scenario: Solo, yesterday's trip for a friend
- **GIVEN** one offline player on the summary of a daily gone on with after its day turned
- **WHEN** they look for its words
- **THEN** they are there with "Copiar la clave", and a friend who types them walks the same islands, but for the secret cay
