# Spec Delta

## ADDED Requirements

### Requirement: A handmade island's variants
A handmade island MAY list variants as a chain does, each with a weight against the island's own (the standard's) weight, and a variant MAY be drawn whole: a second hand-drawn layout that stands in the island's place. The variant SHALL be drawn per visit by the same raffle as a chain's variants, on dice of its own seeded by the run seed, the island's index and the island's id, so every peer draws the same one; run seed 0 always gives the standard, and a test may pin an island's variant as it pins a chain's. The drawn layout keeps the island's id, so everything that reads the island by id (the journey, spawn rules, parajes, route starts, the history) reads it as the same island, and it is then dressed with the island's parajes as the standard is. A dressed island's text SHALL name its variant, so a client whose own island differs builds the host's island, variant included, from the text alone. A standard island, drawn or dressed, keeps exactly the text and island hash it had before any variant could be listed. An island's variant names it, keeps NPCs away and gives the landing line as a chain variant does. With exactly 1 player, offline, the same island is drawn.

#### Scenario: The village is drawn on a run seed
- **GIVEN** the shipped coast cay and a run seed whose island 2 draws the village
- **WHEN** island 2 is resolved
- **THEN** its layout is the village's under the id `coast_cay`, its variant is `caserio`, and its dressed text names the variant

#### Scenario: A standard coast cay is unchanged
- **GIVEN** run seeds 1 to 40 whose island 2 draws the standard coast cay
- **WHEN** each is resolved with the shipped coast cay and with a copy that lists no variant
- **THEN** both give the same text and the same island hash

#### Scenario: A client builds the host's village from its text
- **GIVEN** the dressed text of a village drawn for a run seed
- **WHEN** a client builds the island from that text
- **THEN** its layout's rows, pick-ups, signs and variant are the host's, and its hash is the host's

#### Scenario: Run seed 0 is the standard
- **GIVEN** the shipped coast cay and no pin
- **WHEN** island 2 is resolved for run seed 0
- **THEN** it is the coast cay as drawn, with no variant

### Requirement: A building over each roof
When the island's shelter art stands a building over its roofed cells, the island scene SHALL stand one building over each separate block of those cells (cells joined side to side or corner to corner), each centred on its own block with its origin on the block's back edge, so an island with several roofs shows several buildings. An island with one block shows one building, as before. Drawing only: what shelters a player does not change. With exactly 1 player nothing differs.

#### Scenario: Three houses in the village
- **GIVEN** the village's layout
- **WHEN** the island scene is built
- **THEN** it stands three fishermen's houses, one over each house's roof

#### Scenario: One post on the bunker
- **GIVEN** the standard coast cay's layout
- **WHEN** the island scene is built
- **THEN** it stands one watch post over the post's block, where it stood before

### Requirement: The fishing village
The coast cay SHALL list the variant `caserio` with weight 0.5 against the standard's 1.0, so about one coast cay in three is the fishing village (`docs/ISLANDS.md` "Chain variants", coast cay Variant B). It is drawn whole: the coast cay's own coast, lagoon, dunes, landing, workbench, raft site, palms, aloe, rope cache, flotsam line, driftwood and dry grass, with the observation post gone from the rocky point and the village standing there instead. The village is three fishermen's houses down the point, each a 3×3 roof (the island's only shade, its shelter and its hiding places), each with a wall slogan that has a reply written under it and a grapefruit that comes back each dawn; between them they hold 2 bicycle tubes, 2 55-gallon drums and the signal mirror. The rusted well among the houses is a drinking spot with the lagoon's brackish water. The dock on the bay holds a fuel jug. Behind the houses, on the point's east shore, lie the almendrón's parts (pliers, the propeller, 6 nails, 2 drums and 2 rope). Its routes are the raft (guaranteed), Ramón's cove (rolled at 0.4, as on the standard) and the almendrón (rolled at 0.6; offered, its car waits on the water beside its parts). The island is named "El caserío" ("The fishing village") with its own description, and each player says one line on landing. Tania, whose story is the post, does not stand on it. Counts are fixed, not scaled by party size, and exactly 1 player can build the raft from what it holds.

#### Scenario: Solo, landing in the village
- **GIVEN** exactly one offline player whose run's coast cay draws the village
- **WHEN** they land on it
- **THEN** the map page names it "El caserío", their player says the village's line once, three houses stand on the rocky point, no observation post stands, and Tania is not on the island

#### Scenario: The village loads
- **GIVEN** the village's layout
- **WHEN** the island is built
- **THEN** it has 5 palms holding 10 coconuts, its pick-ups are 3 grapefruit, 2 bicycle tubes, 2 drums and 1 mirror in the houses, 1 fuel jug on the dock, the pliers, the propeller, 6 nails, 2 drums and 2 rope behind the houses, 4 aloe, 4 rope and 1 lighter in the cache, 2 inner tubes and 2 plastic jugs on the flotsam line, 8 driftwood and 2 dry grass by the workbench; it has 4 signs (three slogans in the houses and the crossed sticks), two drinking spots (the lagoon and the well), one raft build site, and the houses' cells are its only shaded cells

#### Scenario: Solo, drinking at the well
- **GIVEN** one offline player at the village's well at thirst 50 with thirst drain stopped
- **WHEN** they hold interact there for 2 s
- **THEN** their thirst is 60 at once and 55 thirty seconds later, as at the lagoon

#### Scenario: Solo, the grapefruit comes back
- **GIVEN** one offline player who took the grapefruit from a house in the village
- **WHEN** the next dawn comes
- **THEN** a grapefruit lies in that house again

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped coast cay (standard 1.0, the village 0.5)
- **WHEN** the variant is drawn at island index 2 for run seeds 1 to 400
- **THEN** the village comes on 25% to 42% of them and the standard on the rest

#### Scenario: The almendrón rolls in the village
- **GIVEN** the village drawn for run seeds 1 to 200
- **WHEN** each island's routes are rolled
- **THEN** every one offers the raft, and the almendrón is offered on 45% to 75% of them

## MODIFIED Requirements

### Requirement: Coast cay contents
The coast cay's standard face (the bunker) SHALL hold the observation post on the rocky point (4 nails, 1 mirror; a dead radio and two wall slogans as signs; the only shade), the lagoon, 4 aloe on a dune, a rope cache on the north dune (4 rope, 1 lighter, a crossed-stick sign), a flotsam line (2 inner tubes, 2 plastic jugs), 8 driftwood, 2 dry grass on the dune beside the workbench, 5 palms with 10 coconuts and the raft build site. This changes the counts in `docs/ISLANDS.md` §2, which listed no dry grass. Flotsam and driftwood return after a squall; the dry grass does not. Counts are fixed, not scaled by party size. Under the post's second slogan a scratched note SHALL warn of the coast guard cutter that waits on the crossing out of the coast, and name a rider's two answers to its light: tie down flat on the raft, or paddle for the dark side (la-garita). The line fits the sign note in both languages. The fishing village (`caserio`) keeps all of these but the post and holds its own instead. Exactly 1 player finds the same counts.

#### Scenario: The coast cay loads
- GIVEN the coast cay layout file
- WHEN the island is built
- THEN it has 5 palms holding 10 coconuts, its pick-ups are 4 nails and 1 mirror at the post, 4 aloe on the dune, 4 rope and 1 lighter in the cache, 2 inner tubes and 2 plastic jugs on the flotsam line, 8 driftwood on the beach and 2 dry grass on the dune within 3 tiles of the workbench, it has 4 signs (the radio and two slogans at the post, and the crossed-stick sign), one lagoon drinking spot and one raft build site, and the post's cells are the only shaded cells

#### Scenario: Solo reads the warning at the post
- **GIVEN** one offline player on the coast cay, standing at the post's second slogan
- **WHEN** they press E
- **THEN** the sign note shows the slogan and, under it, the warning naming the guardacostas, tying down and the dark side, within the note's eight lines

### Requirement: Coast cay rocky point
The coast cay's rocky point SHALL narrow toward its southern tip: each of its southmost three rows is at most half as wide, in rock cells, as its widest row. On the standard face the observation post keeps its cells and has rock on all four sides; the fishing village's point is the same rock with the village on it. Exactly 1 player, offline, finds the same point.

#### Scenario: The rocky point narrows round the post
- **GIVEN** the built coast cay
- **WHEN** the rock cells of the rocky point are counted row by row
- **THEN** each of its southmost three rows holds at most half as many rock cells as its widest row
- **AND** every cell next to the observation post's block, on all four sides, is rock
