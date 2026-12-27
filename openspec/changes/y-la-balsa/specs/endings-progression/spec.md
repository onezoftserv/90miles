## ADDED Requirements

### Requirement: The raft's turn
What a run number brings SHALL include whoever it deals for the raft ("Somebody has your raft" of `escape-routes`), as one thing certain beyond the first two islands, whichever heading is taken; and the book of what came out SHALL mark him, with the run's trip, when he calls out and not when the island is walked (the one exception to "The book of what came out"), on each peer whose own player stands on that island. His second opening (`lines.md`) SHALL be read by whoever's own book had him marked with an earlier trip. So the choice of the host's next number gives one not met in more than 10 trips the point of any other thing further on, and one who was dealt and had no raft to come for is still due. A number that was given (the daily, a clave) keeps him, whoever plays it. With exactly 1 player, offline, the same.

#### Scenario: Solo, the one still missing
- **GIVEN** one offline player with 30 trips who met the clerk on trip 25 and the seller on trip 12, with nothing else due, and eight numbers of which only the third deals the seller
- **WHEN** a run is started
- **THEN** it starts with the third

#### Scenario: Solo, dealt and never met
- **GIVEN** a run whose number deals the clerk to island 4 and whose player reaches it with the dolphins
- **WHEN** the book is read
- **THEN** the clerk is not marked

### Requirement: The raft on the last page
When a run ends with a landing, by any of the landing endings, and it is marked with what became of the held raft, the ending's credits SHALL have the line for that door (`lines.md`), by an ending role on the run's flags, as the drowned man's is. One at most, because it happens once a run. A run that did not land has none. With exactly 1 player, offline, the same.

#### Scenario: Solo, the receipt crossed too
- **GIVEN** a run of one offline player marked `balsa:venta:parqueo`
- **WHEN** they land and the ending plays
- **THEN** its credits say "El recibo del parqueo también cruzó. Allá lo miraron y dijeron: qué barato."

#### Scenario: Solo, nobody came
- **GIVEN** a run whose number dealt nobody
- **WHEN** its landing plays
- **THEN** no page speaks of the raft

## MODIFIED Requirements

### Requirement: The host's next number
When a run is built by the player who hosts it or plays alone, and neither a kept run nor anything else gives its number, the game SHALL draw eight numbers, the first as before and the rest from it, and start the run with the best of the eight. A number that deals something this player is not up to yet SHALL be passed over while they are drawn, and never be one of the eight: a neighbour ("A neighbour's turn") in a profile's first 2 trips, and somebody for the raft ("The raft's turn") in the first 4 trips the book itself has seen begin, so whoever comes from an older version, whose book is new, has four trips without him too. After 400 numbers drawn the eight are filled with whatever comes next. Of the eight, a number whose first two islands would both show the looks the last trip marked there SHALL come after every other; then the more points the better, 3 for each thing due on islands 1 and 2 and 1 for each due further on, each thing once and at its nearest place, those further on counted to 2 at most and all together to 3; and among equals the first drawn. A thing is due when the book never marked it or it has waited more than 10 trips ("The book of what came out"). The first trip of a profile SHALL count no points: it starts with the first of the eight. Choosing SHALL write nothing, SHALL draw once from the global dice, SHALL never give 0, and SHALL not look at the secret cay, the party's size or anybody's results. The numbers in this requirement are data. A guest's book plays no part. With exactly 1 player offline it is the player's own book.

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
- **GIVEN** one offline player with an empty profile, and a first number drawn that deals a neighbour, a second that deals the clerk and a third that deals neither
- **WHEN** they start a run
- **THEN** it starts with the third

#### Scenario: Solo, the second trip
- **GIVEN** one offline player on their second trip, and eight numbers of which only the third would open with other looks than the trip before
- **WHEN** a run is started
- **THEN** it starts with the third, and no neighbour comes in it

#### Scenario: Solo, four quiet trips
- **GIVEN** one offline player with an empty profile
- **WHEN** they start 1,000 runs for each of their first five trips
- **THEN** none of the first two deals a neighbour, none of the first four deals anybody for the raft, and at least 400 of the fifth do

#### Scenario: Solo, a veteran with a new book
- **GIVEN** one offline player with 40 finished runs whose profile has no book yet
- **WHEN** they start their first four runs with this version
- **THEN** any of them may bring a neighbour, and none brings anybody for the raft

#### Scenario: Solo, a run that was put down
- **GIVEN** one offline player going on with a kept run
- **WHEN** it is built
- **THEN** it has its own number and nothing was chosen

#### Scenario: The host's book, not the guest's
- **GIVEN** a host and a client with different books
- **WHEN** the host opens a lobby and starts
- **THEN** the number is the one the host's book chooses, and both peers stand on the same island

### Requirement: NPC memory
Everybody a player can talk to on the way SHALL remember them (`remembers_across_runs`), except the drowned man, the smugglers, Teniente Delgado and whoever comes for the party's raft (their second opening goes by the book, "The raft's turn"): they SHALL greet a player who met them in an earlier run with other lines than a stranger's, everyone but Rodríguez in at least two ways that take turns as "Nobody starts over" says. Ramón, Caridad, Fefa, Mirta, Tito, El Loco and Rodríguez SHALL have a further set from the fourth such run on. The profile SHALL count the runs in which its player met each of them, once a run, however the run ended: finished, given up, or kept and then replaced by a new one; for Rodríguez, being questioned by him is meeting him. The nine companions with a greeting for it (condition `LANDED_WITH`) SHALL greet a player whose earlier run landed in Florida with them aboard by speaking of that landing; once heard, in that run or any before, that greeting SHALL give way to the others. The counts SHALL reach the host with the player's keepsakes, checked there, and each player SHALL be greeted by their own past; Rodríguez opens so when anyone he holds is known to him. A greeting that answers this run or its place (a trip shared, the photo in hand, the hurricane, a colleague, the stolen dinghy, a second capture, the mangrove, the dark lighthouse, the freighter) SHALL come first. A known face's greeting SHALL still say what a player needs to know there, in every one of its ways, and none SHALL say where they met before, what was traded or how an earlier run ended, but for the greeting of a landing together. It changes words only: no price, favour or trust. In v3 the AI context of an important NPC SHALL include `returning: true` for such a player.

#### Scenario: Returning player
- **GIVEN** a 1-player offline profile whose last run talked to Ramón twice
- **WHEN** the next run's player first talks to him
- **THEN** he greets them as a face he knows, and the profile counted one run

#### Scenario: A party with one veteran
- **GIVEN** a client who has met Ramón in two runs and a host who never has
- **WHEN** each first talks to him
- **THEN** the client is greeted as a known face and the host as a stranger

#### Scenario: What happened this run
- **GIVEN** a player he has met in five runs, who left the sandbar in his boat this run
- **WHEN** they first talk to him on the reef
- **THEN** he speaks of the trip

#### Scenario: Caught in another run
- **GIVEN** a lone player Rodríguez questioned in an earlier run
- **WHEN** he first catches them in this one
- **THEN** he opens with the face he has on a planilla, in the singular

#### Scenario: A third and a fourth meeting
- **GIVEN** exactly one player offline who met Yoyo in each of three finished runs
- **WHEN** they first talk to him in the next one
- **THEN** he greets them with other words than in the run before, and still says that the tow costs three parts

#### Scenario: Solo, they made it together
- **GIVEN** a 1-player offline profile with one run that landed in Florida with Papo aboard
- **WHEN** the next run's player first talks to him, and the first time of the run after that
- **THEN** the first time he speaks of the day they made it, and the second he greets them as a face he knows

#### Scenario: Solo, a run given up
- **GIVEN** a 1-player offline profile whose first run met Ramón and was given up
- **WHEN** the next run's player first talks to him
- **THEN** he greets them as a face he knows, and the profile counted one run
