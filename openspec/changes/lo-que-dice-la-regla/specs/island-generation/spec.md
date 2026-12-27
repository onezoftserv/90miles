## MODIFIED Requirements

### Requirement: The bottle's wreck
When the party is owed a wreck (crossing "Bottle with a note"), the host SHALL lay it on the next island that loads and has room: on a free sand cell reachable on foot, at least the buried caches' minimum walk from the first landing cell and clear of everything that stands on the island and of its buried caches, picked from the run's seed and the island's index. The wreck is the tuning's heavy find and pick-ups laid beside that cell after the island is furnished (never while it is built), so every peer and every late joiner gets them through their own keepers. The host tells every peer in the run the wreck's island (journey index and layout) and cell, and a joiner once its island has loaded; a peer applies only an index of 1 or more and a cell inside the map. On the wreck's island every peer draws a pole with a rag at the cell, and each peer's libreta writes once, a few seconds after landing, which way the pole lies from the landing (north, south, east or west). An island that loads again gets its wreck again on the same cell; another layout under the same index, such as the secret cay reached from it, gets none. An island with no such cell gets none and the wreck stays owed; so does the secret cay, whatever cells it has (secret-cay: nobody died there). Solo: one offline player finds the pole, the heavy find and the pick-ups, and nothing is sent.

#### Scenario: Solo lands on the wreck's island
- **GIVEN** a solo run offline that fished a bottle out
- **WHEN** the party reaches the next island
- **THEN** a pole stands on a sand cell at least 8 tiles of walking from the landing, the heavy find and the pick-ups lie within a tile and a half of it, the libreta says which way it is, and no message was sent

#### Scenario: A malformed message
- **GIVEN** a client's keeper
- **WHEN** it is told of a wreck on island 0 or at a cell off the map
- **THEN** it keeps no wreck

#### Scenario: On to the secret cay
- **GIVEN** a solo run offline on the wreck's island
- **WHEN** the party leaves it for the secret cay
- **THEN** the cay has no pole, no heavy find and no pick-ups of the wreck

#### Scenario: Solo, owed as they reach the cay
- **GIVEN** a solo run offline that is still owed the wreck, since the island before had no room for it, and that heads for the secret cay
- **WHEN** the party reaches the cay, and then the island after it
- **THEN** nothing of the wreck is on the cay, and the island after it has it

### Requirement: The funeral
The funeral's set piece (`the_funeral`) SHALL stand once for every companion who dies, with no dice, on the island where the party has the body. For a companion lost at sea, the host SHALL lay its body on the first island the party lands on after the loss that has a shore cell for it: a beach cell with water on one of its four sides, not flooded by the tide, no roof, no palm, tide pool, workbench, chest, sign, scenery or standing POI on it, not a landing cell, from 6 to 14 tiles from the first landing cell, one of them by dice of its own (the run seed, the island's number and the companion's id); with none in that band, the shore cell nearest past it, and with none past it, the one farthest from the first landing cell. An island with no shore cell (the buoy) lays nothing and the body waits for the next; and so it waits on the secret cay, whatever shore it has, where nobody died. For a companion who dies ashore, its body lies where it fell and its grave SHALL be the nearest cell within 6 tiles of it whose ground takes a shovel (beach, dune, scrub, hammock or casuarina), not flooded by the tide, unroofed and uncluttered; with none, nothing stands. Either way the host SHALL set the run flag `set_piece:the_funeral:<companion id>` when the body's place is settled (or found to be none), and a companion with that flag never gets another. Solo: the one offline player meets the body the same way.

#### Scenario: Solo, the sea gives the body back
- **GIVEN** one offline player who crossed with Marisol on a raft that broke with no tube left over, the funeral pinned to stand
- **WHEN** the next island loads
- **THEN** Marisol's body lies on a beach cell beside the water, 6 to 14 tiles from the landing, with its grave on that cell, and the run has the flag `set_piece:the_funeral:marisol`

#### Scenario: Solo, a death ashore
- **GIVEN** one offline player and Alfredo, who dies on the sand of the coast cay with no pill left, the funeral pinned to stand
- **WHEN** the host steps on
- **THEN** his body still lies where he fell and his grave stands on the nearest sand cell within 6 tiles of it

#### Scenario: Once for each
- **GIVEN** a run with the flag `set_piece:the_funeral:marisol`
- **WHEN** a later island loads
- **THEN** no body of hers lies on it

#### Scenario: No shore, no body yet
- **GIVEN** a companion lost at sea and an island with no beach cell beside the water
- **WHEN** it loads
- **THEN** no body lies on it and the run has no funeral flag for that companion, and the next island with a shore cell gets the body

#### Scenario: Held off in the suites
- **GIVEN** the GUT hook holding the set pieces off and nothing pinned
- **WHEN** a companion dies
- **THEN** no grave stands

#### Scenario: Solo, the sea brings nobody to the cay
- **GIVEN** one offline player whose companion was lost on the crossing to the secret cay
- **WHEN** the cay loads, and then the island after it
- **THEN** no body lies on the cay, and it lies on the island after it

### Requirement: The raft's cost per head
The level's raft site SHALL ask, for each living, connected player still on the island past the first, 2 more driftwood and 1 more rope, added to the last build stage that lists them (the rail): 6/2/3 driftwood, inner tubes and rope for 1 player, then 8/2/4, 10/2/5 and 12/2/6. The host sets the party when the site is placed and whenever the count changes, and tells every client; deposits already made stay, and a smaller party simply asks less. A player who left by a route, at sea or waiting on the next shore, or who is held off the island, no longer counts. Every island of the journey with a raft site holds the extra units ("Per-head island contents"), so the materials for a party's raft are on the island that held a solo raft's. On an island off the journey (the secret cay), whose contents are never scaled, the raft SHALL ask any party for what it asks one player for (secret-cay "The cay asks for what it holds"). Mends and fittings cost the same for any party. With exactly 1 player the raft is the recipe as written.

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

#### Scenario: One of four stays behind
- **GIVEN** a 4-player run whose raft left with three of them
- **WHEN** the fourth reads the fresh site
- **THEN** it asks for 6 driftwood, 2 inner tubes and 3 rope, on every peer

#### Scenario: Two on the secret cay
- **GIVEN** a 2-player run on the secret cay
- **WHEN** the raft site is placed, and when one of them leaves the run
- **THEN** it asks for 6 driftwood, 2 inner tubes and 3 rope both times, on every peer
