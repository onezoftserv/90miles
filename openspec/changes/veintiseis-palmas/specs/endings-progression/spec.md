## ADDED Requirements

### Requirement: The hotel on the last page
When a run ends that landed at the hotel, its last page SHALL have one line more, a guest's review: one for a party that was never walked out, one for a party of which somebody was, once (flag `hotel:paseo`), and one for more than once (`hotel:paseos`); both flags are kept with a run that is put down (`lines.md`). It stands where the page tells of whom the party met and is not repeated anywhere else on it. With exactly 1 player, offline, the same.

#### Scenario: Solo, never walked out
- **GIVEN** one offline player who landed at the hotel, freed the raft and was never walked out
- **WHEN** the run ends, landed or lost
- **THEN** the last page says that the front desk still hasn't heard

#### Scenario: Solo, another island
- **GIVEN** one offline player whose island 2 was the village
- **WHEN** the run ends
- **THEN** the last page has no review

## MODIFIED Requirements

### Requirement: The host's next number
When a run is built by the player who hosts it or plays alone, and neither a kept run nor anything else gives its number, the game SHALL draw eight numbers, the first as before and the rest from it, and start the run with the best of the eight. A number that deals something this player is not up to yet SHALL be passed over while they are drawn, and never be one of the eight: a neighbour ("A neighbour's turn") in a profile's first 2 trips; Felo ("Felo's turn") in the first trip the book itself has seen begin, El amarillo ("The man in yellow's turn") in the first 3 of those, and somebody for the raft ("The raft's turn") in the first 4, so whoever comes from an older version, whose book is new, has those trips without them too. While something waits in the tin ("The tin"), a number that offers its kind of island at neither of the forks out of islands 2 and 3 SHALL be passed over the same way. After 400 numbers drawn the eight are filled with whatever comes next. Of the eight, a number whose first two islands would both show the looks the last trip marked there SHALL come after every other, and in the first 4 trips the book itself has seen begin one whose island 2 is the hotel ("The hotel" of `island-generation`) SHALL come after those too; then the more points the better, 3 for each thing due on islands 1 and 2 and 1 for each due further on, each thing once and at its nearest place, those further on counted to 2 at most and all together to 3; and among equals the first drawn. A thing is due when the book never marked it or it has waited more than 10 trips ("The book of what came out"). The first trip of a profile SHALL count no points: it starts with the first of the eight that is not the hotel's. Choosing SHALL write nothing, SHALL draw once from the global dice, SHALL never give 0, and SHALL not look at the secret cay, the party's size or anybody's results. The numbers in this requirement are data. A guest's book plays no part. With exactly 1 player offline it is the player's own book.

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
- **GIVEN** one offline player with an empty profile, and a first number drawn that deals a neighbour, a second that deals the clerk, a third that deals Felo, a fourth that deals El amarillo and a fifth that deals none of them and whose island 2 is not the hotel
- **WHEN** they start a run
- **THEN** it starts with the fifth

#### Scenario: Solo, the second trip
- **GIVEN** one offline player on their second trip, and eight numbers of which only the third would open with other looks than the trip before and is not the hotel's
- **WHEN** a run is started
- **THEN** it starts with the third, and no neighbour comes in it

#### Scenario: Solo, four quiet trips
- **GIVEN** one offline player with an empty profile
- **WHEN** they start 1,000 runs for each of their first five trips
- **THEN** none of the first deals Felo, none of the first two deals a neighbour, none of the first three deals El amarillo, none of the first four deals anybody for the raft, and at least 400 of the second deal Felo, of the fourth El amarillo and of the fifth somebody for the raft

#### Scenario: Solo, a veteran with a new book
- **GIVEN** one offline player with 40 finished runs whose profile has no book yet
- **WHEN** they start their first four runs with this version
- **THEN** any of them may bring a neighbour, the first does not bring Felo, the first three do not bring El amarillo, and none brings anybody for the raft

#### Scenario: Solo, something waits in the tin
- **GIVEN** one offline player with a rope waiting in the tin on the lighthouse's kind of island, and 10 trips
- **WHEN** they start 1,000 runs, each from that same book
- **THEN** every one of them offers the lighthouse as island 4; and with an empty tin, between 640 and 780 do

#### Scenario: Solo, a run that was put down
- **GIVEN** one offline player going on with a kept run
- **WHEN** it is built
- **THEN** it has its own number and nothing was chosen

#### Scenario: The host's book, not the guest's
- **GIVEN** a host and a client with different books
- **WHEN** the host opens a lobby and starts
- **THEN** the number is the one the host's book chooses, and both peers stand on the same island

#### Scenario: Solo, no hotel for a newcomer
- **GIVEN** one offline player with an empty profile
- **WHEN** they start 1,000 runs for each of their first five trips, each trip from the book the one before left
- **THEN** none of the first four has the hotel unless all eight numbers did, no number was passed over for having it, and between 200 and 500 of the fifth have it
