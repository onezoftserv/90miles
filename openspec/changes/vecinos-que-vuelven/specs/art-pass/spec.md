## ADDED Requirements

### Requirement: The looks of the two who come back
The two neighbours, the two people ashore and the two letters SHALL be drawn by our own painter in the size of the game's people (`docs/ART_RULES.md`), as `docs/v2/art/vecinos-que-vuelven.md` shows. At sea, nine rows of one sheet, each with the water over what is under it and two frames that rock: the rowboat, about 3 tiles long, one end in her paint and the other in his, with the two back to back, an oar each, each pointing over their own end; the same boat from its other three sides, so that it goes round slowly until they speak and again when nobody has answered; once it is answered, the boat rowed one way, the one who was right pointing ahead; and the bottle, round, green and corked, with a form that shows its two boxes and a pencil on a string, told from the run's other bottle, and once it is answered with the X in the box that was checked. While both speak, neither bubble SHALL cover the other, a face, the prompt or the raft's own numbers, with either size of letters. Ashore the two SHALL be composed from the tracked people parts with a clothing ramp each, she in a wide sun hat and he with a diving mask on his forehead, so that they are the two from the boat at a glance and look like no player; they SHALL stand looking away from each other, and face to face once somebody has settled it. The two letters SHALL have an item icon each, told from each other and from every paper of the game: the form with its box marked, and a page with a flower. No brand, name, flag or letter. The look SHALL change nothing in the simulation and is the same with 1 player.

#### Scenario: Solo recognizes them
- **GIVEN** a capture of the rowboat alongside and one of the two on the sand of island 2, by one offline player
- **WHEN** both are looked at side by side
- **THEN** her clothes and his are the same colours in both

#### Scenario: Solo hears both
- **GIVEN** one offline player with the rowboat alongside, once with the normal letters and once with the large ones
- **WHEN** the screen is captured at 640×360 right after he has answered her
- **THEN** both lines are read whole, hers over her hat and his over hers, and neither is on a meter or on the course strip
