## ADDED Requirements

### Requirement: Shipwreck reef contents
Island `wreck_freighter` SHALL be a generated rocky key (96×72 cells, 1,300–1,700 land cells, a rock shore with a little beach on the west lee, rock and scrub inside) holding four POIs: the freighter's hull (the signature, a standing POI on the rock shore, 5 tiles from the water whose 3×3 camp is the island's only shade, drawn as the hull over the camp), the flotsam line, the palms and Ramón's son's raft on the rock shore. Within 4 tiles of the hull lie 8 nails, 3 cans of food, the caldero, 2 cloth, a rope and the binoculars. Driftwood lies on the beach (4) and on the rock shore (2), dry grass in the scrub (2). It offers the raft and one or two of the wreck repair, the fishing boat, the dolphins and the sail. It has no growth row and no shape deal: the same size at any index. Exactly 1 player can build a raft from what it holds and carries every find alone.

#### Scenario: A solo wreck holds a raft and the galley
- **GIVEN** island 5 of `wreck_freighter` generated for a 1-player run, for each of six run seeds
- **WHEN** its pick-ups are counted
- **THEN** every island was accepted, the hull's `poi` line is in its text, its only shaded cells are the hull's 9, nothing lies on or behind the hull, and it holds at least 6 driftwood, 2 inner tubes and 3 rope, and by the hull 8 nails, 3 cans of food, the caldero, 2 cloth and the binoculars

#### Scenario: Solo lands under the hull
- **GIVEN** a 1-player run, offline, on a journey whose second island is `wreck_freighter`
- **WHEN** the crossing ends
- **THEN** the hull is drawn over its camp, the camp's 9 cells are shade, and the player picks up the caldero, the cans and the binoculars by the hull alone

### Requirement: Shipwreck reef threats
The shipwreck reef SHALL draw land crabs on its shore at night and the reef's sea creatures (morays, reef sharks and El Tigre, its boss) by the same rules as a reef; no coast guard patrol comes to it. With exactly 1 player the same rules hold.

#### Scenario: The patrol never comes to the wreck
- **GIVEN** the content catalog
- **WHEN** the creatures whose island spawn rules match family shipwreck are listed
- **THEN** the land crab, the moray, the reef shark and El Tigre are among them, each by one rule, and the patrol boat is not

#### Scenario: Solo night on the wreck
- **GIVEN** a 1-player run, offline, on island `wreck_freighter` with creatures on
- **WHEN** night falls and the patrol is called
- **THEN** land crabs come out and no patrol boat appears in any phase
