## MODIFIED Requirements

### Requirement: A choice says what it costs
A set piece's choice that takes an item from the player who picks it, or their Salud, SHALL say so in its label, in both languages, and one that takes time SHALL say how many hours. The radio contest's prompt SHALL say that the call uses up the VHF radio. Solo: the same words, read by the one player who pays.

#### Scenario: Solo at the radio contest
- **GIVEN** one offline player with a VHF radio at El Loco's radio while the station is on
- **WHEN** the prompt offers the call
- **THEN** it says the radio is used up, before they press

#### Scenario: Solo at the queue
- **GIVEN** one offline player at the queue at the well
- **WHEN** they read the choices
- **THEN** cutting in says it costs Salud, and waiting says it takes 5 hours

### Requirement: The radio contest at El Loco's cave
On an on-graph island whose chain fits the radio contest's set piece (`radio_contest`: the rocky key by its chain id, in both its looks, the colony and the quarry; content-data "A set piece's place filters") and that holds the piece's POI (the radio cave), the contest SHALL stand when the piece's roll holds for that island: `chance` 0.5 on dice of its own (the run seed, the island's number in the run and the piece's id), never at run seed 0 and never before its `min_island`, so every peer knows it with no message and no other roll of the island moves. A run in which the contest was won (its choice's run flag) never stands it again.

The show SHALL air once in the stay, at the first moment its clock trigger holds (data: at night, from 30 s into the night to 150 s into it, 21:00 to 01:00) while a player is on the island (not every one put to sea, gone by a route or dead), and stay on the air for 150 s (data). A stay that lands too late in the night waits for the next night's window; a party that put to sea first never hears it. As it starts, every player on the island reads that El Loco's radio, batteries or none, has picked up a Miami station giving a prize to the first balsero who calls, and that whoever has a VHF radio should run to the cave.

While it is on the air, a player who can act (alive, on their feet, nobody's captive, on the island) and carries the VHF (`docs/ITEMS.md`, anywhere in the inventory) MAY hold interact 3 s (data) at the radio in the cave mouth (the cave's anchor, within interact reach) to call the station; the call comes before El Loco's talk beside it. The first call held to its end while that holds SHALL win: the VHF leaves the caller's inventory (its one call), every living player within 6 tiles of the caller gains 15 Ánimo, the host sets the run flag `pescador_concurso` (its line: content-data "Flag lines"; what it brings: crossing "The Miami fisherman on the Strait") and the contest's choice flag, and the show is over. When the show runs out with no call, every player on the island reads that a lady from Hialeah won it and the signal went the way it came; nothing else changes. A player off the island reads neither the opening line nor the closing one. The contest lays nothing, calls no patrol and moves nothing of the island's. Solo: the one offline player hears it, calls and gains the Ánimo alone.

#### Scenario: Solo, the call
- **GIVEN** one offline player on the rocky key (island 4) carrying the VHF, the contest's roll holding there
- **WHEN** the show is on the air and the player, at the radio, holds interact 3 s
- **THEN** the VHF is gone, the player's Ánimo is 15 higher, `pescador_concurso` is set and its line shows once, and the show is over

#### Scenario: No radio, no call
- **GIVEN** the same player carrying no VHF, at the radio while the show is on the air
- **WHEN** the prompt is read
- **THEN** no call is offered, and when the show runs out the flag is not set and the closing line shows

#### Scenario: Only at night
- **GIVEN** the contest's roll holding on the rocky key and one player on it
- **WHEN** the clock runs from the landing at noon to 20:59, and then to 21:00
- **THEN** the show is not on the air before 21:00, it is from 21:00, and it goes off the air 150 s later

#### Scenario: Too late in the night
- **GIVEN** the contest's roll holding and the party landing at 02:00
- **WHEN** the rest of that night passes
- **THEN** the show does not air that night, and airs at the next 21:00 if a player is still on the island

#### Scenario: Once a stay
- **GIVEN** a show that ran out with no call
- **WHEN** the next night's 21:00 comes on the same stay
- **THEN** it does not air again

#### Scenario: The party gone first
- **GIVEN** one offline player on the rocky key the contest's roll holds for, who puts to sea before 21:00
- **WHEN** the night's window comes
- **THEN** the show does not air and the player reads nothing of it

#### Scenario: Only the rocky key
- **GIVEN** the contest's set piece pinned to stand
- **WHEN** a reef and a rocky key are furnished as island 4
- **THEN** the rocky key has the contest and the reef has none

#### Scenario: One stay in two
- **GIVEN** 2,000 run seeds and island 4
- **WHEN** the contest's roll is read for each
- **THEN** it holds for 45 to 55% of them, and never at run seed 0

#### Scenario: Nothing else moves
- **GIVEN** one run seed with the contest pinned to stand and pinned not to stand on the rocky key
- **WHEN** the island is built and furnished
- **THEN** its rows, POIs, pick-ups, creatures and NPCs are the same

### Requirement: The twin bars
The sandbar SHALL list the variant `gemelos` with weight 0.5 against the standard's 1.0, so about one run in three starts on the twin bars (`docs/ISLANDS.md` "Chain variants", sandbar Variant B). It is drawn whole, as a handmade island's variant is ("A handmade island's variants"): two bars of beach, dune and brush with 1,650–1,800 land cells between them (tide pools included), at least four brush patches of 8–15 cells, and a channel of shallows 4 to 6 cells wide between them, open to deep water at both ends.
- **The north bar** holds the ruined hut with its shade, workbench and loot (1 tarp, 2 driftwood, 1 knife, 2 rope), the hut note just south of it, 3 palms and the solo spawn point within 4 tiles of the hut.
- **The south bar** holds the flotsam line on its beach facing the channel (2 inner tubes, 3 plastic jugs, 1 rope, refreshed after a squall), the raft build site on that beach, the 3 tide pools and 3 palms.
- **Both bars** hold 6 driftwood on the beaches (refreshed after a squall) and 3 dry grass on the dunes. The 6 palms hold 7 coconuts for one player, scaled for a party by the per-head rule.
- **The ford.** At one place the channel narrows to exactly 2 cells of shallows between beaches, so the low tide's band uncovers both and the bars join by dry ground while the tide is out. Elsewhere, and at the ford at high tide, crossing is a swim. A sign on the ford's north bank tells it.
- **Stingrays.** Four stingrays (`raya`) stand on the layout's own cells in the channel's shallows, each at least 2 cells from any land cell and at least 4 cells from either ford cell, with the stingray's own sting and counters.
- **Starts.** The co-op spawn points 1 and 3 are on the north bar and 2 and 4 on the south bar, each on sand, each 20–30 tiles from the next in join order, so a party of two starts one on each bar.
- **Routes and dressing** are the crescent's: the raft and the binoculars swim, Ramón's boat rolled at 0.3, and the crescent's parajes rules.

The island is named "Los bancos gemelos" ("The twin sandbars") with its own description, and each player says one line when the run starts there. Counts are fixed, not scaled by party size, apart from the coconuts. Every pick-up, palm, tide pool, the workbench and the raft build site can be reached on foot or wading from every spawn point, so exactly 1 player, offline, can build the raft alone.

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
