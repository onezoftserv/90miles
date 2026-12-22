# Spec delta: art-pass

## ADDED Requirements

### Requirement: No two houses alike
Where an island stands several houses from one scene, each SHALL wear the picture of its place among them, counted from the north, so every peer sees the same street with nothing sent. In the fishing village the north house is blue, the middle one green and the south one salmon under palm thatch, all on the same foot with the same door and windows. The middle one keeps the pictures the raft in its living room gives it. Drawing only; solo, offline, it is the same.

#### Scenario: The street
- **GIVEN** one offline player in the fishing village
- **WHEN** the three houses are drawn
- **THEN** from north to south they are blue, green and thatched, and at night the same windows light in each

### Requirement: The village's dock
The fishing village's dock SHALL be drawn as a wreck that runs from the sand out over the bay, more posts than planks, lying flat under whoever swims past it. No cell under it changes: the water stays water. Solo, offline, it is the same.

#### Scenario: It reaches the sea
- **GIVEN** one offline player in the fishing village at any tide
- **WHEN** the dock is drawn
- **THEN** its near end lies on the sand by the fuel jug and its far end stands in the water

### Requirement: What people brought
A set piece's look made of people SHALL be able to hold the things they brought, each at its own place, sorted by its foot with the people and the players, and gone when they go. The wedding has an arch of palm leaves behind the couple, a table with the cake and the rum and a radio on a crate; they stay, as the party does. The queue at the well has a vessel for each one in it, a stone with a hat that keeps a turn at its end, and the list beside the well. Drawing only: nothing of it can be used, taken or bumped into. Solo, offline, it is the same.

#### Scenario: The queue breaks up
- **GIVEN** one offline player at the queue, its jugs beside its people
- **WHEN** the player's choice ends the queue
- **THEN** the people, their jugs, the stone and the list are all gone

#### Scenario: The wedding goes on
- **GIVEN** the wedding with its arch, table and radio
- **WHEN** the couple has married
- **THEN** all of it still stands

## MODIFIED Requirements

### Requirement: The village's art
The fishing village's standing pieces SHALL be drawn by own-work art in the master palette, rimmed by the structure builder like every structure sheet: the fishermen's house (48×48: a plank house with a patched zinc roof, an open dark doorway and a net hung on its side, in three coats by "No two houses alike", the middle one faded sea green, drawn standing on its roofed 3×3 like the family's house, one over each of the village's three roofs; the island's shelter art for the coast cay's `caserio`, whose roofs take the hut shade) and the rusted well (24×24: the lighthouse well's stone ring with a rust-red frame, a broken crank and murky water, an upright decor). The dock on the bay has a picture of its own ("The village's dock"). The grapefruit, the grapefruit steak and the bicycle tube get their own icons (16×16). Their sources are hand-drawn files in the art fixes folder with licence blocks in both licence files; the art checks and the art unit tests pass. Drawing only: nothing in the simulation reads it. With exactly 1 player nothing differs.

#### Scenario: The village stands drawn
- **GIVEN** island 2 drawing the village, for a 1-player run
- **WHEN** it is drawn
- **THEN** a fishermen's house is drawn over each of its three roofs, the rusted well and the dock at their cells, and no watch post, each in master palette colours

#### Scenario: The bunker keeps its post
- **GIVEN** island 2 drawing the standard coast cay
- **WHEN** it is drawn
- **THEN** the watch post is drawn over its block and no fishermen's house stands
