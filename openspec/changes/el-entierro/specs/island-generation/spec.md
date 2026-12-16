## ADDED Requirements

### Requirement: The funeral
The funeral's set piece (`the_funeral`) SHALL stand once for every companion who dies, with no dice, on the island where the party has the body. For a companion lost at sea, the host SHALL lay its body on the first island the party lands on after the loss that has a shore cell for it: a beach cell with water on one of its four sides, not flooded by the tide, no roof, no palm, tide pool, workbench, chest, sign, scenery or standing POI on it, not a landing cell, from 6 to 14 tiles from the first landing cell, one of them by dice of its own (the run seed, the island's number and the companion's id); with none in that band, the shore cell nearest past it, and with none past it, the one farthest from the first landing cell. An island with no shore cell (the buoy) lays nothing and the body waits for the next. For a companion who dies ashore, its body lies where it fell and its grave SHALL be the nearest cell within 6 tiles of it whose ground takes a shovel (beach, dune, scrub, hammock or casuarina), not flooded by the tide, unroofed and uncluttered; with none, nothing stands. Either way the host SHALL set the run flag `set_piece:the_funeral:<companion id>` when the body's place is settled (or found to be none), and a companion with that flag never gets another. Solo: the one offline player meets the body the same way.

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
