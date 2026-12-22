## ADDED Requirements

### Requirement: The neighbours' looks
Each neighbour SHALL be drawn by our own painter in the size of the game's people (`docs/ART_RULES.md`), seen in the sea with the water over what is under it, with two frames that rock and a wake while they move: a man sitting on a slab of foam with a line in the water; a man in a truck tire's tube with a bag held on his head; a man sitting back in an inner tube with his arms crossed; an inspector with a cap and a clipboard on a two-seat pedal boat; a manatee seen from above and behind, 3 tiles long and swimming head first towards the raft; a swimmer with a cap and goggles, as a woman or a man by the run's dice, swimming the same way as the raft and slower, so that the raft overtakes them; a man sitting in an old fridge on its back; and the floating things' empty raft with a paper nailed to its post. They SHALL ride the sea with everything else that floats, and carry no real brand, name, flag or uniform badge. The points on the rail use the game's own prompt. The look SHALL change nothing in the simulation and is the same with 1 player.

#### Scenario: Solo at the rail
- **GIVEN** one offline player at the point of the man in the tube
- **WHEN** the screen is captured at 640×360
- **THEN** his bubble, the prompt and the raft's own numbers do not cover one another

#### Scenario: On a phone
- **GIVEN** the same moment on the phone's screen
- **WHEN** the player presses the use button
- **THEN** the hold runs as at any other point, with nothing new to learn
