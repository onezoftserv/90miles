## ADDED Requirements

### Requirement: A neighbour's turn
What a run number brings SHALL include its neighbour at sea, as a thing certain on the first two islands, and the book of what came out SHALL mark a neighbour, with the run's trip, as the meeting ends (answered or gone by) on each peer whose own player is a rider. So the choice of the host's next number gives a neighbour not met in more than 10 trips the points of any other near thing. A number that was given (the daily, a clave) keeps its neighbour. With exactly 1 player offline the same.

#### Scenario: Solo, the one still missing
- **GIVEN** one offline player with 30 trips who met every neighbour but the inspector within the last ten, with nothing else due, and eight numbers of which only the sixth deals him
- **WHEN** a run is started
- **THEN** it starts with the sixth

#### Scenario: Solo, dealt and never met
- **GIVEN** a run whose number deals the courier and whose player dies on island 1
- **WHEN** the book is read
- **THEN** the courier is not marked

### Requirement: The neighbour in the ending
When a run ends with a landing, by any of the landing endings, and its neighbour's file has a line for the answer the run was marked with, the ending's credits SHALL have that line (`lines.md`), by an ending role on the run's flags, as the drowned man's is. One at most, because a run has one neighbour. A goodbye without an answer has no line, nor has a run that did not land: those sent back and those who stayed on the storm key hear nothing of them. With exactly 1 player the same.

#### Scenario: A solo landing after the ferry
- **GIVEN** a run of one offline player marked `vecino:camara:no`
- **WHEN** they land and the ending plays
- **THEN** its credits say "El ferry todavía no ha salido. El número cinco sigue guardao."

#### Scenario: Nobody answered
- **GIVEN** a run marked `vecino:camara:pasa`
- **WHEN** its landing plays
- **THEN** no page speaks of him

## MODIFIED Requirements

### Requirement: The host's next number
When a run is built by the player who hosts it or plays alone, and neither a kept run nor anything else gives its number, the game SHALL draw one number as before and seven more from it, and start the run with the best of the eight: for a profile's first 2 trips (data) a number that deals a neighbour ("A neighbour's turn") SHALL come after every number that deals none; then a number whose first two islands would both show the looks the last trip marked there SHALL come after every other; then the more points the better, 3 for each thing due on islands 1 and 2 and 1 for each due further on, each thing once and at its nearest place, those further on counted to 2 at most and all together to 3; and among equals the first drawn. A thing is due when the book never marked it or it has waited more than 10 trips ("The book of what came out"). The first trip of a profile SHALL count no points: it starts with the first number drawn that deals no neighbour, or with the first drawn when all eight deal one. Choosing SHALL write nothing, SHALL draw once from the global dice, SHALL never give 0, and SHALL not look at the secret cay, the party's size or anybody's results. The number of candidates, the trips and the points are data. A guest's book plays no part. With exactly 1 player offline it is the player's own book.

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
- **GIVEN** one offline player with an empty profile, and eight numbers of which the first deals a neighbour and the second does not
- **WHEN** they start a run
- **THEN** it starts with the second

#### Scenario: Solo, the second trip
- **GIVEN** one offline player on their second trip, and eight numbers of which the third is the first without a neighbour, and would show the looks of the trip before
- **WHEN** a run is started
- **THEN** it starts with another number without a neighbour when there is one, and with the third when there is none

#### Scenario: Solo, a run that was put down
- **GIVEN** one offline player going on with a kept run
- **WHEN** it is built
- **THEN** it has its own number and nothing was chosen

#### Scenario: The host's book, not the guest's
- **GIVEN** a host and a client with different books
- **WHEN** the host opens a lobby and starts
- **THEN** the number is the one the host's book chooses, and both peers stand on the same island
