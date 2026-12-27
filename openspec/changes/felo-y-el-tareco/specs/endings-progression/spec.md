## ADDED Requirements

### Requirement: Felo's turn
What a run number brings SHALL include Felo with his business ("Felo and his business" of `npcs-dialogue`), as one thing certain on island 1, a thing apart for each business; and the book of what came out SHALL mark it as it marks what stands on an island that is walked. So the choice of the host's next number gives a business not met in more than 10 trips its 3 points. A number that was given (the daily, a clave) keeps him, whoever plays it. With exactly 1 player, offline, the same.

#### Scenario: Solo, the business still missing
- **GIVEN** one offline player with 30 trips who met five of his businesses in the last ten and never the sculptor, with nothing else due, and eight numbers of which only the sixth deals the sculptor
- **WHEN** a run is started
- **THEN** it starts with the sixth

#### Scenario: Solo, marked by walking
- **GIVEN** a run whose number deals the plumber
- **WHEN** its one player stands on island 1 and never goes near him
- **THEN** the book has the plumber marked with this trip

### Requirement: The big thing on the last page
When the crossing that lands the party ends with Felo's thing come ashore, the host SHALL mark the run with it (`tareco:<id>`) before any peer is told that they landed; nothing else sets that mark. In the four endings that land, a marked run's credits SHALL have that thing's line (`lines.md`), by an ending role of Felo's on the run's flags, as the drowned man's is. A run that did not land, or ends with the family on the storm key, has none. With exactly 1 player, offline, the same.

#### Scenario: Solo, ninety miles with a toilet
- **GIVEN** one offline player who lands on the raft that carries the toilet
- **WHEN** the ending plays
- **THEN** its credits say "Cruzaste noventa millas con una taza de baño. En la primera esquina hay tres, en la acera, gratis."

#### Scenario: Solo, left on the last bar
- **GIVEN** one offline player who brought the chair as far as island 6 and leaves it by another way than the raft
- **WHEN** they land
- **THEN** no page speaks of the chair

#### Scenario: Solo, lost within sight of land
- **GIVEN** one offline player whose raft breaks up on the last crossing with the bust aboard, and who swims ashore
- **WHEN** the ending plays
- **THEN** no page speaks of the bust

## MODIFIED Requirements

### Requirement: The host's next number
When a run is built by the player who hosts it or plays alone, and neither a kept run nor anything else gives its number, the game SHALL draw eight numbers, the first as before and the rest from it, and start the run with the best of the eight. A number that deals something this player is not up to yet SHALL be passed over while they are drawn, and never be one of the eight: a neighbour ("A neighbour's turn") in a profile's first 2 trips; Felo ("Felo's turn") in the first trip the book itself has seen begin, and somebody for the raft ("The raft's turn") in the first 4 of those, so whoever comes from an older version, whose book is new, has those trips without them too. After 400 numbers drawn the eight are filled with whatever comes next. Of the eight, a number whose first two islands would both show the looks the last trip marked there SHALL come after every other; then the more points the better, 3 for each thing due on islands 1 and 2 and 1 for each due further on, each thing once and at its nearest place, those further on counted to 2 at most and all together to 3; and among equals the first drawn. A thing is due when the book never marked it or it has waited more than 10 trips ("The book of what came out"). The first trip of a profile SHALL count no points: it starts with the first of the eight. Choosing SHALL write nothing, SHALL draw once from the global dice, SHALL never give 0, and SHALL not look at the secret cay, the party's size or anybody's results. The numbers in this requirement are data. A guest's book plays no part. With exactly 1 player offline it is the player's own book.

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
- **GIVEN** one offline player with an empty profile, and a first number drawn that deals a neighbour, a second that deals the clerk, a third that deals Felo and a fourth that deals none of them
- **WHEN** they start a run
- **THEN** it starts with the fourth

#### Scenario: Solo, the second trip
- **GIVEN** one offline player on their second trip, and eight numbers of which only the third would open with other looks than the trip before
- **WHEN** a run is started
- **THEN** it starts with the third, and no neighbour comes in it

#### Scenario: Solo, four quiet trips
- **GIVEN** one offline player with an empty profile
- **WHEN** they start 1,000 runs for each of their first five trips
- **THEN** none of the first deals Felo, none of the first two deals a neighbour, none of the first four deals anybody for the raft, and at least 400 of the second deal Felo and of the fifth somebody for the raft

#### Scenario: Solo, a veteran with a new book
- **GIVEN** one offline player with 40 finished runs whose profile has no book yet
- **WHEN** they start their first four runs with this version
- **THEN** any of them may bring a neighbour, the first does not bring Felo, and none brings anybody for the raft

#### Scenario: Solo, a run that was put down
- **GIVEN** one offline player going on with a kept run
- **WHEN** it is built
- **THEN** it has its own number and nothing was chosen

#### Scenario: The host's book, not the guest's
- **GIVEN** a host and a client with different books
- **WHEN** the host opens a lobby and starts
- **THEN** the number is the one the host's book chooses, and both peers stand on the same island
