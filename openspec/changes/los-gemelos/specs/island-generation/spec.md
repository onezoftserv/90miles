# Spec Delta

## ADDED Requirements

### Requirement: The twin bars
The sandbar SHALL list the variant `gemelos` with weight 0.5 against the standard's 1.0, so about one run in three starts on the twin bars (`docs/ISLANDS.md` "Chain variants", sandbar Variant B). It is drawn whole, as a handmade island's variant is ("A handmade island's variants"): two bars of beach, dune and brush with 1,650–1,800 land cells between them (tide pools included), at least four brush patches of 8–15 cells, and a channel of shallows 4 to 6 cells wide between them, open to deep water at both ends.
- **The north bar** holds the ruined hut with its shade, workbench and loot (1 tarp, 2 driftwood, 1 knife, 2 rope), the hut note just south of it, 3 palms and the solo spawn point within 4 tiles of the hut.
- **The south bar** holds the flotsam line on its beach facing the channel (2 inner tubes, 3 plastic jugs, 1 rope, refreshed after a squall), the raft build site on that beach, the 3 tide pools and 3 palms.
- **Both bars** hold 6 driftwood on the beaches (refreshed after a squall) and 3 dry grass on the dunes. The 6 palms hold 7 coconuts for one player, scaled for a party by the per-head rule.
- **The ford.** At one place the channel narrows to exactly 2 cells of shallows between beaches, so the low tide's band uncovers both and the bars join by dry ground while the tide is out. Elsewhere, and at the ford at high tide, crossing is a swim. A sign on the ford's north bank tells it.
- **Stingrays.** Four stingrays (`raya`) stand on the layout's own cells in the channel's shallows, each at least 2 cells from any land cell and at least 4 cells from either ford cell, with the stingray's own sting and counters.
- **Starts.** The co-op spawn points 1 and 3 are on the north bar and 2 and 4 on the south bar, each on sand, each 20–30 tiles from the next in join order, so a party of two starts one on each bar.
- **Routes and dressing** are the crescent's: the raft and the binoculars swim, Ramón's boat rolled at 0.3, and the crescent's parajes rules.

The island is named "Los bancos gemelos" ("The twin bars") with its own description, and each player says one line when the run starts there. Counts are fixed, not scaled by party size, apart from the coconuts. Every pick-up, palm, tide pool, the workbench and the raft build site can be reached on foot or wading from every spawn point, so exactly 1 player, offline, can build the raft alone.

#### Scenario: Solo, starting on the twin bars
- **GIVEN** exactly one offline player whose run's island 1 draws the twin bars
- **WHEN** the run starts
- **THEN** the map page names it "Los bancos gemelos", their player says the twin bars' line once, they stand within 4 tiles of the hut on the north bar, and the inner tubes and the raft build site are on the south bar

#### Scenario: The twin bars load
- **GIVEN** the twin bars' layout
- **WHEN** the island is built
- **THEN** it has 1,650–1,800 land cells, 6 palms holding 7 coconuts, one workbench, the hut's cells are the only shaded cells, its pick-ups are 1 tarp, 2 driftwood, 1 knife and 2 rope in the hut, 2 inner tubes, 3 plastic jugs and 1 rope on the flotsam line, 6 driftwood on the beaches and 3 dry grass on the dunes, it has 2 signs, 3 tide pools, one raft build site and 4 stingray posts, and every land cell, palm, pick-up, tide pool, the workbench and the raft build site is reachable over land and shallows from every spawn point

#### Scenario: The ford dries at low tide
- **GIVEN** the built twin bars
- **WHEN** the tide's band is worked out
- **THEN** both ford cells are in the band, so at low tide a walk from the solo spawn point to the raft build site over land alone exists, and with the band under water it does not

#### Scenario: The stingrays keep their cells
- **GIVEN** the built twin bars
- **WHEN** the stingray posts are read
- **THEN** there are 4, each on shallows, at least 2 cells from any land cell and at least 4 cells from either ford cell, so no low tide uncovers one

#### Scenario: Solo, a stingray in the channel
- **GIVEN** one offline player on the twin bars at high tide, not crouching and without sandals, at 100 health
- **WHEN** they swim onto a stingray's cell
- **THEN** the stingray stings them and their health drops, and a player who crosses the same cell crouching is not stung

#### Scenario: A duo starts on different bars
- **GIVEN** a host and a client whose run's island 1 draws the twin bars
- **WHEN** the run starts
- **THEN** one stands on the north bar and the other on the south bar, 20–30 tiles apart, and both see the same island

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped sandbar (standard 1.0, the twin bars 0.5)
- **WHEN** the variant is drawn at island index 0 for run seeds 1 to 400
- **THEN** the twin bars come on 25% to 42% of them and the standard on the rest

#### Scenario: A standard sandbar is unchanged
- **GIVEN** run seeds 1 to 40 whose island 1 draws the standard sandbar
- **WHEN** each is resolved with the shipped sandbar and with a copy that lists no variant
- **THEN** both give the same text and the same island hash

#### Scenario: A copy of the sandbar draws as the sandbar
- **GIVEN** a copy of the shipped sandbar made under another id
- **WHEN** its variant is drawn for run seeds 1 to 40, and again with the sandbar pinned to the crescent
- **THEN** it draws what the sandbar draws on every seed, and the crescent under the pin

## MODIFIED Requirements

### Requirement: Handmade sandbar
The first island of every run SHALL be the handmade sandbar (*el banco de arena*, `docs/ISLANDS.md` §1), read from an island layout data file, not generated: an open crescent of beach, dune and sea-grape brush opening east, in shallows and deep water, larger than the 640×360 view, with 940–1,100 land cells, land 10–20% of its cells and no land cell more than 6 tiles from water. Its arc is about 90 tiles along the middle, a walk of about 22–25 s for one player at the walking speed (4 tiles/s). Moving or adding a palm, a pick-up or a spawn point SHALL need only a data change. On about one run in three the sandbar draws its variant, the twin bars ("The twin bars"), in the crescent's place under the same id; the rules of this requirement and of the sandbar's other requirements describe the crescent.

#### Scenario: The sandbar is data
- GIVEN the sandbar layout file
- WHEN the island is built
- THEN it is larger than 640×360 px, it has 940–1,100 land cells, 10–20% of its cells are land, and no land cell is more than 6 tiles from water
