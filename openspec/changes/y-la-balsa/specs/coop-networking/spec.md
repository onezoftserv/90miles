## ADDED Requirements

### Requirement: The held raft on every peer
The host alone SHALL decide who has the raft and everything that happens with it, and SHALL send two things. **The state**, whole, on every change: the card; whether he is on his way or at the raft; the cells of his umbrella, the windows and each person, and the cap he wears; the stamps given and what he keeps; when his hours are up; what is owed, whether anything was given and whether he was answered right; the questions left; whom he is asking, which question, what he offered them and when its time is up; and the door it ended by. So every peer draws the same people, reads the same prompt, panel and goal row, and lets its own player wait. **What is said**, as a line's id with its number, to whoever is on that island at that moment. A walk is told once and drawn by each peer alone. A joiner, or a player who comes back, SHALL get the state, with people and things where they stand, and no line. What a client asks for (a stamp, to pay, to be asked, an answer, to cut, to untie) goes to the host, which checks that the player is living, on their feet, free and within reach, and that the thing can be done now; of what a client offers the seller it takes only what is still owed. A refused ask SHALL be answered to the one who asked, never in silence. The right answer to a question SHALL not be sent. With exactly 1 player, offline, nothing is sent.

#### Scenario: A client gets a stamp
- **GIVEN** a host and a client, the client at the window whose turn it is
- **WHEN** the client holds for 1 s
- **THEN** both see the clerk walk there and change his cap, both read the stamp's line, and both prompts say 1 of 3

#### Scenario: Somebody joins half way
- **GIVEN** a clerk who has given two stamps
- **WHEN** a client joins
- **THEN** they see him, his umbrella and the three windows where they stand, read "2 de 3" at the raft, and read none of the lines already said

#### Scenario: Somebody paid in between
- **GIVEN** a client whose panel offers 4 coconuts, and a host who has just given 3
- **WHEN** the client picks to give 4
- **THEN** one is taken, and the raft is free on both peers

#### Scenario: Solo sends nothing
- **GIVEN** exactly one offline player
- **WHEN** they get the three stamps
- **THEN** everything applies and nothing was sent to anyone
