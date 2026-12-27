## ADDED Requirements

### Requirement: What every screen shows holds for each reader
A text that every peer shows of something one player did or met on an island (the outcome of a set piece, the line for water, a plane, a drone or a boat that saw somebody, a favour already done) SHALL be true for whoever did it and for whoever only reads of it, wherever they stand: it names the thing it speaks of, and it says "you" only of what holds for each reader. A line about teammates SHALL hold for one and for several, or be chosen by how many there are. With exactly 1 player, offline, the same texts are shown and hold too.

#### Scenario: Far from the suitcase
- **GIVEN** a host and a client on the same cay, the client's player at the mother-in-law's suitcase and the host's on another beach
- **WHEN** the client picks the food
- **THEN** both read that it was in the mother-in-law's suitcase, and neither is told that they took it

#### Scenario: Solo at the line for water
- **GIVEN** exactly 1 player, offline, who waits in the line
- **WHEN** the turn comes
- **THEN** the line says that the turn came and what it gave

### Requirement: A run read on two screens
The project SHALL hold a scene that plays a whole run of two friends in two processes, the host's and the one that joins, and writes for each screen every text it shows, in order, with the second of the run and who says it, and a tool that starts both and writes the two on one page. It SHALL take the run's seed, each screen's language, the bot's policy, and the island on which the friend joins or leaves. It is for reading by hand and is not part of the game that is shipped. With exactly 1 player there is `screen_diary.tscn`.

#### Scenario: One text, one row
- **GIVEN** a goal on screen whose count goes from 0/3 to 1/3 while it stays
- **WHEN** the diary is written
- **THEN** it holds that goal once
