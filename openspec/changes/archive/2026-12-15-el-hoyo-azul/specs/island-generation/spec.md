# Spec Delta

## ADDED Requirements

### Requirement: The hole painter
The `BLUE_HOLE` layout rule SHALL be painted from seeded integer steps: the reef painter's land, rock shore, lee beach and interior (`docs/ISLANDS.md` reef chain), with the rank cut taking the hole's cells more; then one round hole cut where the land is widest: a land cell at least 7 cells (Chebyshev) from the sea is its middle, every cell within 3 of the middle (squared distance at most 12) is deep water, every other cell beside one of those (8 ways) is brackish water, and every land cell beside the brackish ring is limestone rock. The hole joins no other water, and nothing from the sea is put in it (see creatures-ai "Water shut in by land is no one's sea"). An attempt with no land cell 7 cells from the sea paints nothing and is drawn again. Every POI, pick-up and dry cell SHALL be reachable from the landing over land and shallows. Every peer paints the same island.

#### Scenario: A hole in the middle of the cay
- **GIVEN** the reef chain with its blue hole's overrides, for a 1-player run, for each of run seeds 1 to 200
- **WHEN** island 4 is generated
- **THEN** none uses the chain's fallback island, each has exactly one body of water that does not reach the grid's edge, made of a deep disc of 37 cells ringed by brackish water one cell wide, with no deep cell beside a land cell, every land cell beside the ring is rock, and the land count is inside the chain's land cells

#### Scenario: Nothing has to be swum
- **GIVEN** the same islands
- **WHEN** paths over land and shallows only are checked from the first landing cell
- **THEN** every pick-up, palm, POI anchor and the raft site can be reached, and every POI's centre is inside its walk band

### Requirement: The blue hole
The reef chain (`reef_traps`) SHALL list the variant `hoyo` with weight 0.5 against the standard's 1.0, so about one reef cay in three is the blue hole (`docs/ISLANDS.md` "Chain variants", reef Variant B). The island is named "El hoyo azul" ("The blue hole") with its own description, and each player says one line on landing. Its signature POI is the hole (`hoyo_azul`), placed first, and its overrides set the layout rule to `BLUE_HOLE`, the guaranteed POIs to the lobster traps (with the NPCs who stand there), the flotsam line, the palm grove and the empty raft, the rolled zones to the sea grape alone and the POI count to 5–6: on no stage of the reef's growth is the limestone cave built, so the island has no cave shade, no seep and no low-tide chamber. Its size and growth, routes, pick-ups and creature rules are the chain's. The hole's POI anchors on its rim (`LAGOON_EDGE`, within 60 s of the landing) and stands a sign there: «CUIDAO: HOYO AZUL. EL FONDO NO SE VE.», and under it «Ahí abajo 'tá el motor de Chicho. El que lo saque, que lo use... si los peces león lo dejan». Five to seven lionfish hang on the hole's brackish ring, at least 2 cells apart; their posts roll after every other post rule, so no other island's creatures move, and the standard reef (which has no brackish water) has none. A standard reef's text and hash are unchanged. Exactly 1 player can build a raft from what the island holds and reach every POI without swimming.

#### Scenario: Solo, landing at the blue hole
- **GIVEN** exactly one offline player whose next island is a reef cay that draws the blue hole
- **WHEN** they land on it
- **THEN** the map page names it "El hoyo azul", their player says the hole's line once, the hole's sign stands on its rim, the lobster traps are placed and no cave is, and five to seven lionfish hang on the brackish ring

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `reef_traps` chain (standard 1.0, the blue hole 0.5)
- **WHEN** the variant is drawn at island 4's index for run seeds 1 to 400
- **THEN** the blue hole comes on 25% to 42% of them and the standard reef on the rest

#### Scenario: A standard reef keeps its hash
- **GIVEN** run seeds 1 to 40 whose reef cays draw the standard
- **WHEN** their islands are generated
- **THEN** each has the same text and island hash as before the blue hole existed

### Requirement: Diving for the outboard
On an island whose hole POI asks for dives (`PoiData.dive_count`, 3 for the hole), the host SHALL count a dive when a player diving in the hole's deep water spends 3 s of one dive within 1.5 tiles of the hole's middle; a dive counts once however long it lasts, and a dive that ends sooner counts nothing. Every counted dive is told to every player with the count so far ("Le diste un tirón al motor (1/3)"). When the count reaches the POI's dives, its outboard (`wreck_motor`, a heavy find) comes up onto the rim cell nearest the hole's middle, every player is told, and no further dive counts. The count is the party's: any players' dives add up, and a client's dive is counted by the host from that player's simulated movement. One offline player makes all three dives. The count is kept for the island's stay and starts again on another island.

#### Scenario: Solo, three dives raise the outboard
- **GIVEN** exactly one offline player swimming at the hole's middle with 100 energy
- **WHEN** they dive three times, staying 3.5 s within 1.5 tiles of the middle each time
- **THEN** each dive is told with its count, and after the third the outboard lies as a heavy find on the rim and the player is told

#### Scenario: A short dive counts nothing
- **GIVEN** the same player
- **WHEN** they dive and come up after 2 s at the middle
- **THEN** the count stays at 0

#### Scenario: Diving at the edge counts nothing
- **GIVEN** the same player diving 2.5 tiles from the hole's middle for 5 s
- **WHEN** the dive ends
- **THEN** the count stays at 0

#### Scenario: Two divers share the count
- **GIVEN** a host and a client at the hole's middle
- **WHEN** the host makes one counted dive and the client two
- **THEN** the outboard comes up after the client's second dive, on both peers
