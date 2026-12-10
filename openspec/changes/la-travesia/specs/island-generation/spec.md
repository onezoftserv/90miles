## ADDED Requirements

### Requirement: Islands by journey index
The island keeper SHALL build island `n` of a run from the journey (journey "Travel follows the journey"): a handmade layout by its id, or a chain's island generated from the run seed and `n`, so a journey that repeats a chain (four `reef_traps` cays at indexes 3 to 6) gives four different islands, the same on every peer. Each island knows its index, and its ramp stage is `Journey.stage(n)`. With exactly 1 player, offline, the same islands are built.

#### Scenario: Four reefs in one solo run
- **GIVEN** a 1-player run, offline, with run seed 1
- **WHEN** the player reaches islands 3, 4, 5 and 6
- **THEN** each is the `reef_traps` island generated for run seed 1 at that index, with that island hash

### Requirement: Per-head island contents
The host SHALL lay an island's contents for the living, connected players it counts (dropped and dead players do not count), on generated and handmade islands alike, without changing the layout or its hash. Consumables (the coconuts on its palms and every pick-up of an item tagged food) are the layout's units × (1 + 0.6 per player past the first), rounded half up: ×1, ×1.6, ×2.2, ×2.8. A water pick-up (an item tagged water and not food: the reef's seep) gives 1 more cup per player past the first: 2, 3, 4, 5, and its dawn refill gives the same. On an island with a raft site, each item the raft asks more of per player (crafting: driftwood 2, rope 1) has that many more units. Added units go one at a time round the item's cells, or the palms, in reading order. A player who joins later brings their share at once; nothing is taken back when a player dies or drops. An off-graph layout (the secret cay) is never scaled. This is the only party rule for island contents: it replaces "Party scaling on generated islands" (×0.8 driftwood per extra player), and a layout's `scaling` field is no longer read. The numbers are in `party_tuning.tres`. With exactly 1 player nothing is scaled.

#### Scenario: A solo reef is the layout
- **GIVEN** the host of a 1-player run, offline, arriving on island 3 of `reef_traps`
- **WHEN** the pick-ups are placed
- **THEN** every pick-up of the layout lies there with its count: 8 driftwood, 9 rope (8 before `island-zones`), 2 inner tubes and a seep of 2 cups

#### Scenario: The reef by party size
- **GIVEN** island 3 of `reef_traps`
- **WHEN** its host places the pick-ups for 1, 2, 3 and 4 living, connected players
- **THEN** the driftwood is 8, 10, 12 and 14, the rope 9, 10, 11 and 12 (8 to 11 before `island-zones`), the inner tubes 2 each time, the seep 2, 3, 4 and 5 cups, and the island hash is the same each time

#### Scenario: The coast cay for four
- **GIVEN** the handmade coast cay, whose palms hold 10 coconuts
- **WHEN** its host lays it for 4 players
- **THEN** the palms hold 28 coconuts, there are 6 more driftwood and 3 more rope than for 1 player, and the nails are unchanged

#### Scenario: A late joiner
- **GIVEN** a reef laid for 1 player
- **WHEN** a second player joins
- **THEN** 2 more driftwood, 1 more rope and 1 more cup lie on the island, and nothing is laid twice

### Requirement: The ramp on islands
An island's consumables and water SHALL thin with its ramp stage: 20% fewer for each stage past stage 1 (×1 at stages 0 and 1, then ×0.8, ×0.6, ×0.4; `run-bot`, 2026-12-08: it was 10%), applied with the per-head factor and rounded half up, never below 1 unit of a kind the island holds. The raft's materials (driftwood, rope, inner tubes) never thin, so every reef keeps the materials for a raft and for mends. A creature spawn rule may name a stage from which it spawns one more (`extra_from_stage`): the reef's sharks are 3, and 4 from stage 3 (island 5). With exactly 1 player the same holds.

#### Scenario: Solo reefs thin out
- **GIVEN** a 1-player run whose reef layouts hold a palm grove of 5 coconuts and a seep of 2 cups
- **WHEN** the player reaches islands 3, 4, 5 and 6 (stages 1 to 4)
- **THEN** the coconuts are 5, 4, 3 and 2, the cups 2, 2, 1 and 1, and the driftwood is 8 and the rope 9 on each

#### Scenario: Four players on the last reef
- **GIVEN** a 4-player run on island 6 (stage 4)
- **WHEN** the island is laid
- **THEN** a grove of 5 holds 6 coconuts and the seep gives 2 cups

#### Scenario: One more shark
- **GIVEN** a 1-player run
- **WHEN** the reef's sharks spawn on island 4 and on island 5
- **THEN** there are 3 on island 4 and 4 on island 5

### Requirement: The raft's cost per head
The level's raft site SHALL ask, for each living, connected player past the first, 2 more driftwood and 1 more rope, added to the last build stage that lists them (the rail): 6/2/3 driftwood, inner tubes and rope for 1 player, then 8/2/4, 10/2/5 and 12/2/6. The host sets the party when the site is placed and whenever the count changes, and tells every client; deposits already made stay, and a smaller party simply asks less. Every island with a raft site holds the extra units ("Per-head island contents"), so the materials for a party's raft are on the island that held a solo raft's. Mends and fittings cost the same for any party. With exactly 1 player the raft is the recipe as written.

#### Scenario: Solo raft
- **GIVEN** a 1-player run, offline
- **WHEN** the player reads the raft site
- **THEN** it asks for 6 driftwood, 2 inner tubes and 3 rope

#### Scenario: A raft for four
- **GIVEN** a 4-player run
- **WHEN** the raft site is placed
- **THEN** it asks for 12 driftwood, 2 inner tubes and 6 rope, the rail stage asking 8 driftwood and 4 rope, on every peer

#### Scenario: A second player joins mid-build
- **GIVEN** a 1-player raft site with 6 driftwood deposited
- **WHEN** a second player joins
- **THEN** the site asks for 8 driftwood and still holds the 6
