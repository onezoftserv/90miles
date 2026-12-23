## ADDED Requirements

### Requirement: The neighbours' looks
Each neighbour SHALL be drawn by our own painter in the size of the game's people (`docs/ART_RULES.md`), as `docs/v2/art/vecinos-de-mar.md` shows: ten rows of one sheet, each with the water over what is under it and two frames that rock. They are a man sitting on a sawn block of packing foam with a line in the water; a man in a truck tire's tube with a bag held on his head; a man sitting back in an inner tube with his arms crossed and a 4 in his cap, in a row for each side of the raft because a number is never mirrored; an inspector with a cap and a clipboard on a two-seat pedal boat; a manatee seen from above, 3 tiles long and swimming nose first down its lane, towards whoever looks; a swimmer with a cap and goggles, as a woman or a man by the run's dice, in a front crawl, swimming the same way as the raft and slower, so that the raft overtakes them; a man sitting in an old fridge on its back; and a small empty raft of their own with a post and a paper nailed to it. While they are alongside, those who float the way the raft goes SHALL leave a wake like the raft's; those seen from the side have their foam line, and the manatee the water it parts. They SHALL ride the sea with everything else that floats, and carry no real brand, name, flag or uniform badge. The points on the rail use the game's own prompt. All but the manatee SHALL be drawn at their place beside the raft from their opening line until they drift off, and the words of those who speak SHALL hang over their own figure, clear of the course strip, the meters and, where there is room, the riders' heads: with the large letters a line that would take more than two rows SHALL be laid wider, in two. The look SHALL change nothing in the simulation and is the same with 1 player.

#### Scenario: Solo at the rail
- **GIVEN** one offline player at the point of the man in the tube
- **WHEN** the screen is captured at 640×360
- **THEN** his bubble, the prompt and the raft's own numbers do not cover one another

#### Scenario: Solo with the large letters
- **GIVEN** one offline player with the large letters, and the man in the tube saying the longest of his lines, on either side of the raft
- **WHEN** the screen is captured at 640×360
- **THEN** his bubble has two rows, hangs over his cap, and covers neither the course strip and its warning, the meters, the prompt nor the player

#### Scenario: On a phone
- **GIVEN** the same moment on the phone's screen
- **WHEN** the player presses the use button
- **THEN** the hold runs as at any other point, with nothing new to learn
