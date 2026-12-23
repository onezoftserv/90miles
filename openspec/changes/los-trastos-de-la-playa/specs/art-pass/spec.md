## ADDED Requirements

### Requirement: Things at a person's size
A thing that people use, open, read or lie on SHALL be drawn at its size beside a person of 16×28: a workbench at least two people wide and no taller than one, a chest low and wider than a person, a fridge and the tide's staff taller than a person, a bed and a hammock a person fits in, a sailing board longer than its rider. Every sign SHALL be wider than a person and stand clear of the ground, each look with an outline of its own. A picture SHALL grow up and to its sides from the place where the thing stands: no cell, reach, seat, collision or state follows the picture. The pictures are painted by a tool from no outside pack, the same every run. A solo player sees the same things at the same sizes.

#### Scenario: A solo player's camp
- **GIVEN** a single offline player with a workbench and a sign beside them
- **WHEN** both are drawn
- **THEN** each stands bottom-centre on its own place, the bench is at least 32 px wide, and neither has moved

#### Scenario: A chest beside a person
- **GIVEN** the chest's two looks
- **WHEN** they are measured
- **THEN** shut it is wider than a person and at most six tenths as tall, and open its lid stands higher

#### Scenario: A solo rider on a board
- **GIVEN** one offline player on a board's crossing
- **WHEN** the board and its wake are drawn
- **THEN** the board they stand on is still two tiles, the picture reaches past both ends, and the ripple and the wake start at the drawn nose and tail

### Requirement: Each slogan has its wall
Every slogan of `game/resources/consignas.tres` SHALL name the wall it is painted on (`ConsignaData.look`, a key of `StructureArtData.sign_looks`), and no two SHALL share one. A wall SHALL show a word of its slogan and, under it, the slogan's mark in charcoal, so that the found note's order can be matched by sight. Reading a wall is still what counts for the order.

#### Scenario: A solo player with the found note
- **GIVEN** one offline player on an island with slogans, who has read that the rooster comes first
- **WHEN** they walk by the walls
- **THEN** the wall with a rooster under its word is the one to read first

### Requirement: What is dug or pegged out is ground
A dug pit, a hidden cache and the plot of a thing to be built SHALL be drawn as marks in the ground: decals with no closed outline of their own, while what stands or lies in them (pegs, crossed sticks, a rag, a tied cloth) keeps its line. In a dug pit and in an emptied cache the dark SHALL be the biggest shape, under a lit far wall, and the two SHALL be told apart by shape: the pit as long as a person, the emptied cache smaller, with its sticks and its rag thrown beside it. A solo player sees the same.

#### Scenario: A lone digger tells the two holes apart
- **GIVEN** one offline player who dug a pit with the shovel-oar and emptied a hidden cache
- **WHEN** both are drawn
- **THEN** both show a dark hole flat on the sand, the pit is the wider one, and only the cache has the sticks and the red rag beside it

### Requirement: A state is read first
The look that says what a thing holds or does SHALL differ from its other looks in the brightest or the darkest shape of the picture, not in a few pixels: bait, a catch and a torn side in the fish trap (the ground shows through a robbed one), whole tiles in the open domino box, the sleeper's head and body under the bed's net, each page laid in the manual. Writing that a player must read SHALL reach 3:1 against its board. What drifts by on the crossing SHALL be drawn as something afloat: flowers thrown on the water lie cut and flat, never as a growing plant.

#### Scenario: A solo player comes back to their trap
- **GIVEN** one offline player's fish trap
- **WHEN** it is empty, baited, holds a catch and is robbed
- **THEN** each look is a frame of its own, and only through the robbed one is the sand seen

#### Scenario: Flowers on the crossing, solo
- **GIVEN** one offline player on the crossing
- **WHEN** the flowers drift by
- **THEN** the picture is three cut flowers lying on the water, not the shore's tuft

## MODIFIED Requirements

### Requirement: The solar still is drawn from frames
The solar still SHALL be drawn from a sheet of its own, built from a hand source by the structure builder and outlined in the structures' dark tones, with one still frame per look: `empty`, `one` and `two` by the cups waiting in it (any more than two show `two`), and `empty_drip` and `one_drip` while it counts sun with room for a cup. The frame stands on the still's ground line on whole pixels. Drawing never changes the still's cups or its count of sun, and the same holds with exactly 1 player, offline.

#### Scenario: A still through a sunny day
- **GIVEN** a still set in the sun with no cups
- **WHEN** it counts sun, holds one cup and counts on, then holds two
- **THEN** it draws `empty_drip`, `one_drip` and `two`, each a frame of its own sheet

#### Scenario: Night over a still with a cup in it
- **GIVEN** a still holding one cup
- **WHEN** the night comes and it stops counting
- **THEN** it draws `one`

#### Scenario: A solo player's still
- **GIVEN** a single offline player's still that has counted 160 s of sun
- **WHEN** it is drawn
- **THEN** it draws `one_drip` from its sheet, and its cups and its count of sun are what they were

### Requirement: The rain catcher shows its tarp
The rain catcher SHALL be drawn with a tarp slung over its barrel in every frame, as tall as a person, the water showing in the tarp's mouth while it holds at least one cup, in the same frame size. A solo player sees the same.

#### Scenario: A solo player's catcher fills
- **GIVEN** a solo player who built a rain catcher
- **WHEN** it is empty and then holds one cup
- **THEN** both frames show the tarp, and the second shows water in its mouth

### Requirement: The piling
The sign look `pilote` SHALL draw the piling: a concrete column taller than a person, standing in the water with a rusted board bolted to it, in the master palette with the 1 px dark outline, anchored bottom-centre on its cell like every sign. Drawing only.

#### Scenario: The piling has its look
- **GIVEN** the structure art
- **WHEN** the sign texture of look `pilote` is asked
- **THEN** it is a picture of its own, taller than a person, not the plain sign board

### Requirement: The buoy's art
The steel deck SHALL be drawn on the plain layer with tiles of its own: a row of `plain.png` and a block of `plain_shore.png`, recoloured from the wreck interior's planks into grey steel plates with rivets and rust in the master palette, so a deck cell beside water shows the deck's edge and a flooded deck cell is drawn as shallows. The mast is drawn by its own sign look (`boya`): a yellow-painted mast with its dark lamp and the painted channel, as tall as the piling. The art never changes the simulation.

#### Scenario: Every terrain kind has its tiles
- **GIVEN** the terrain art table
- **WHEN** the steel deck is looked up
- **THEN** it has a layer, a plain row and a shore block, and the art check reports no problem

### Requirement: Signs show what they are
An island sign SHALL be drawn by its data's optional look: a dead radio on a crate, two crossed sticks in a sand mound, a piece of wall with a painted word, a hand-painted plate, or, with no look or an unknown one, today's board. A new look is an art data entry with no script edit. The coast cay's radio, its two wall slogans and its crossed sticks use their looks. A solo reader sees the same signs.

#### Scenario: The coast cay's signs, solo
- **GIVEN** the coast cay built for one offline player
- **WHEN** its four signs are drawn
- **THEN** the radio sign shows the radio, the two slogans show the slogan fragment, the crossed-stick sign shows the sticks, and reading any of them opens its note as before

#### Scenario: A sign with no look
- **GIVEN** a layout whose sign has no look
- **WHEN** it is drawn
- **THEN** it shows the board
