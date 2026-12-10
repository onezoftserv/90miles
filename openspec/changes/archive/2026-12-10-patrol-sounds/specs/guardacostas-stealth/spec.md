# Spec Delta

## ADDED Requirements

### Requirement: Stepped landing warning
While a patrol boat's squad rows in to its landing, every peer SHALL be warned in the steps the cue data names (3 or 4, as rising fractions of the dinghy's row, `Creature.dinghy_t`): each time the row passes a step's fraction the peer's player hears that step's cue once, each step louder than the one before and no lower in pitch, panned to the side of the viewer the landing cell is on (centred when it is straight ahead or behind, fully to one side at the data's distance). The first step sounds as the dinghy sets out. The steps derive only from the host's synced row, so a shorter row plays them closer together and a row that jumps plays only the step reached; nothing plays once the squad is ashore, rowing out or gone. A boat first seen while already rowing in plays nothing for the steps it has passed. A player who has left the island hears none. The warning needs no teammate: one offline player hears and sees it the same.

#### Scenario: Solo hears four rising steps from the east
- **GIVEN** one offline player on the sandbar and the patrol boat's squad rowing in to a landing 8 tiles east of them
- **WHEN** the row goes from 0 to 1
- **THEN** exactly four cues play, at 0, 0.35, 0.65 and 0.88 of the row, each louder than the last, every one panned to the right, and none after the squad is ashore

#### Scenario: A landing to the west
- **GIVEN** the same player and a landing 8 tiles west of them
- **WHEN** the dinghy sets out
- **THEN** the first step plays panned to the left

#### Scenario: A row that jumps
- **GIVEN** the first step has played
- **WHEN** the next row value this peer sees is 0.95
- **THEN** one cue plays, the last and loudest step

#### Scenario: Seen mid-row
- **GIVEN** a HUD that first sees the boat with its row at 0.5
- **WHEN** it reads the boat
- **THEN** nothing plays; when the row reaches 0.7 the third step plays

### Requirement: The landing warning is drawn on the horizon band
While a squad rows in, the HUD's horizon band SHALL show the patrol's boat chip (the day or night hull, steady, not blinking) at the bearing of the landing cell from the viewing player, slid clear of the top windows as the horizon chip is, with a row of pips under it, one per step of the landing warning; the pips for the steps the row has reached are lit and the rest are dim. The mark is gone when the squad is ashore and while a screen is over the run. It has no text and adds no HUD panel.

#### Scenario: Pips count the steps for a solo player
- **GIVEN** one offline player and a squad rowing in 8 tiles east of them
- **WHEN** the row is at 0, 0.36, 0.66 and 0.9
- **THEN** the band shows one more mark, a 9×7 chip in its right half with four pips under it, and 1, 2, 3 and 4 of them are lit

#### Scenario: Ashore
- **GIVEN** that mark
- **WHEN** the squad steps ashore
- **THEN** the mark is gone

### Requirement: Pisadas
The local player SHALL hear and see how far their own movement carries to the island's patrol. The distance is the one the patrol boat's own rule uses (`PatrolTriggers.movement_reach_tiles`, by which `water_spots` judges): the boat's `water_spot_radius_tiles` while swimming or floating with sight working, and nothing for a dive, for any movement on land, in a weather that disables sight, or on an island with no patrol; with several boats, the longest. Each stride on land plays a step and each stroke in the water plays a stroke, centred, at a level that runs from the data's quiet level (nothing carries) to its loud level (the movement carries as far as a noise the boat answers, `noise_alert_min_radius_tiles`). Each step or stroke whose movement carries also draws a ripple at the player's feet that grows to exactly that distance and fades; a movement that does not carry draws none. A player keeping still while their movement carries (floating) ripples at the data's interval. A dead, downed, captive, taken, dragged or departed player makes no step. Each peer hears and sees only its own player's; one offline player gets it unchanged.

#### Scenario: Solo swims near the patrol's island
- **GIVEN** one offline player on the sandbar, whose patrol boat has a water radius of 6 tiles and answers noises of 8 tiles
- **WHEN** they swim 2.5 tiles
- **THEN** two strokes play, louder than a step on land (three quarters of the way from quiet to loud), and each draws a ripple that grows to 96 px

#### Scenario: Diving, land and fog
- **GIVEN** the same player
- **WHEN** they dive 2.5 tiles, walk, run or crouch 2 tiles, or swim in a weather that disables sight
- **THEN** every cue plays at the quiet level and no ripple is drawn

#### Scenario: The ring is the boat's rule
- **GIVEN** any movement and weather
- **WHEN** a boat in sight is just inside the ripple's reach, and when it is just outside
- **THEN** the boat's water rule spots the player in the first case, when there is a ripple at all, and never in the second

#### Scenario: Retuning the boat retunes the cue
- **GIVEN** the patrol's data changed to a water radius of 3 tiles and a noise radius of 12
- **WHEN** the player swims
- **THEN** the ripple reaches 3 tiles and the stroke plays a quarter of the way from quiet to loud

### Requirement: The patrol cues never change the simulation
The landing warning and Pisadas SHALL only read state the peer already holds. They write nothing to a boat, a body, the session or the noise bus, add no synced property, RPC or autoload, and the ripple is a drawing on the local peer alone.

#### Scenario: Thirty frames of cues
- **GIVEN** one offline player swimming while a squad rows in
- **WHEN** the cues and the band run for 30 frames
- **THEN** the boat's state, landing, row and serials and the player's position, movement, stealth state and meters are unchanged
