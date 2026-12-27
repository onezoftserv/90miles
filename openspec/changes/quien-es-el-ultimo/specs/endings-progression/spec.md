## ADDED Requirements

### Requirement: The book of what came out
Each profile SHALL keep a book: how many trips its player has begun, the run numbers of the last 8 and which trip each was, and for each look, set piece and person of "What a run number brings" the number of the last trip it came out in. A trip SHALL begin when this peer's own player, alive, first stands on an island of a run whose number the book does not hold; so going on with a kept run is the same trip, also when up to seven others were begun in between (after eight the book has let its number go, and it counts as one more). A run whose number was given (the daily, a clave) is a trip like any other the first time; the same number played again while the book holds it ("Otra vez" after a clave, a daily repeated) is the same trip, on purpose: it is the same run, and seeing it twice moves nobody's turn. On each island the player stands on, whichever way the run ends later, the things the run's number put there SHALL be marked with that run's trip, never lowering a later one, and the profile saved at once; what was on a heading not taken SHALL NOT, nor SHALL the first island that a kept run is built on before it is set down where it was left. Run number 0, the secret cay and a lobby nobody starts mark nothing, and neither does a guest's game before it knows the host's number. How long a thing has waited is counted from the trip about to begin: its number less the one the thing is marked with. A profile without a book SHALL begin its trips at the number of runs it had finished. The book SHALL keep at most 256 things, dropping the ones seen longest ago. Two copies of the game open on one profile SHALL keep the larger count of trips and, number by number and thing by thing, the later trip: the one exception to the summed counts of core-services "Two copies of the game share the kept files". Every peer keeps its own book; nothing of it is sent. The book SHALL never change a price, a favour or a rule. With exactly 1 player offline it works the same.

#### Scenario: Solo, an island is walked
- **GIVEN** one offline player with 7 trips in the book
- **WHEN** they start a run whose sandbar is the twin bars and where Marisol waits
- **THEN** the book is on trip 8, and the twin bars and Marisol are marked 8

#### Scenario: Solo, given up on the second island
- **GIVEN** the same player, who reaches the village and picks "Abandonar"
- **WHEN** the summary of what the run was worth shows
- **THEN** the village and what stood in it are marked 8, and nothing of island 3 is

#### Scenario: Solo, going on is the same trip
- **GIVEN** one offline player who left a run on island 2 on trip 8
- **WHEN** they go on with it and reach island 3
- **THEN** the book is still on trip 8 and island 3's things are marked 8

#### Scenario: Solo, two runs kept
- **GIVEN** one offline player who left a solo run on island 2 on trip 8 and then began a group's run, trip 9
- **WHEN** they go on with the solo run and reach island 3
- **THEN** the book is still on trip 9, and island 3's things are marked 8, except those trip 9 had already marked

#### Scenario: A guest keeps their own
- **GIVEN** a host with 30 trips and a client with 2, who land on island 2 together
- **WHEN** each profile is read
- **THEN** both marked the same things, the host's with its trip and the client's with its own, and each book went up by one trip

#### Scenario: Two windows
- **GIVEN** two copies of the game on one profile, one that marked the wedding on trip 9 and one that marked it on trip 10
- **WHEN** both have saved
- **THEN** the book has the wedding on trip 10 and is on trip 10

### Requirement: The host's next number
When a run is built by the player who hosts it or plays alone, and neither a kept run nor anything else gives its number, the game SHALL draw one number as before and seven more from it, and start the run with the best of the eight: a number whose first two islands would both show the looks the last trip marked there SHALL come after every other; then the more points the better, 3 for each thing due on islands 1 and 2 and 1 for each due further on, each thing once and at its nearest place, those further on counted to 2 at most and all together to 3; and among equals the first drawn. A thing is due when the book never marked it or it has waited more than 10 trips ("The book of what came out"). The first trip of a profile SHALL start with the first number drawn. Choosing SHALL write nothing, SHALL draw once from the global dice, SHALL never give 0, and SHALL not look at the secret cay, the party's size or anybody's results. The number of candidates, the trips and the points are data. A guest's book plays no part. With exactly 1 player offline it is the player's own book.

#### Scenario: Solo, not the same two islands again
- **GIVEN** one offline player whose last trip showed the crescent and the standard coast cay
- **WHEN** they start 200 runs, each from that same book
- **THEN** none opens with both of those looks unless all eight numbers did

#### Scenario: Solo, what has waited longest enough
- **GIVEN** one offline player with 30 trips, whose book marks everything on trip 29 but the wedding, marked on trip 12 and so 19 trips waiting, and eight numbers of which only the fifth holds it
- **WHEN** a run is started
- **THEN** it starts with the fifth

#### Scenario: Solo, somebody who never gets far
- **GIVEN** one offline player with 30 trips who never passed island 3, and eight numbers that all bring many things due further on, of which only the fourth has the wedding, due, on island 2
- **WHEN** a run is started
- **THEN** it starts with the fourth

#### Scenario: Solo, no prize for a crowd
- **GIVEN** one offline player with 30 trips, whose book marks everything on trip 29 but two things, both marked on trip 12, and eight numbers of which the second brings one of them on island 2 and the sixth brings both
- **WHEN** a run is started
- **THEN** it starts with the second

#### Scenario: Solo, the first run ever
- **GIVEN** one offline player with an empty profile
- **WHEN** they start a run
- **THEN** its number is the one the dice gave first

#### Scenario: Solo, a run that was put down
- **GIVEN** one offline player going on with a kept run
- **WHEN** it is built
- **THEN** it has its own number and nothing was chosen

#### Scenario: The host's book, not the guest's
- **GIVEN** a host and a client with different books
- **WHEN** the host opens a lobby and starts
- **THEN** the number is the one the host's book chooses, and both peers stand on the same island

## MODIFIED Requirements

### Requirement: A fresh run starts clean
A run started from the summary SHALL start as a run from the title does: full meters and no cause of death, day 1 at 06:00, calm with nothing warned, the sandbar with its own pick-ups and creatures, no crossings, removed players or waiting riders, a new run seed and 1 island reached. Nothing from the run before stays in the run, on the host or on any client of a rematch; what the runs before brought SHALL weigh only on which seed the host starts with ("The host's next number"). This is tested with 1 player, and with a host and a client.

#### Scenario: Solo again
- **GIVEN** a 1-player run that reached the coast cay, ended on day 2 and left a crossing shark circling
- **WHEN** the player picks "Otra vez"
- **THEN** a run starts on the sandbar on day 1 at 06:00, calm, with full meters and no cause, no crossing, only the sandbar's own creatures, a new run seed and 1 island reached

#### Scenario: Drowned mid-crossing, then again
- **GIVEN** a 1-player run that ended when the rider drowned while the crossing still ran
- **WHEN** the player picks "Otra vez"
- **THEN** no crossing is left and the new run is on the sandbar

#### Scenario: The party again
- **GIVEN** a host and a client whose run ended on day 2 with a player removed
- **WHEN** the host picks "Otra vez" and then "Empezar viaje"
- **THEN** on both peers the run is on the sandbar on day 1 with full meters, no removed player, 1 island reached and the same new run seed, different from the old one

#### Scenario: Solo, the choice leaves no trace
- **GIVEN** one offline player whose last three runs are in the book
- **WHEN** a run starts with a seed chosen by that book, and another starts with the same seed given by hand and an empty profile
- **THEN** both hold the same islands, looks, set pieces, people and seas
