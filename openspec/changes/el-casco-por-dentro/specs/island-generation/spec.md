## ADDED Requirements

### Requirement: The freighter's hull
A chain with a ship (`ChainData.hull`, a deck plan drawn cell by cell in data) SHALL have it laid across the east end of its land. The chain's own land is painted first and moved west until it meets the margin; the ship then lies where every cell of her ground rooms, and the two cells before her open bow, are land, and every flooded cell of hers, and the two cells behind her open stern, are deep water. The berth is drawn among the three nearest the middle of the land. An attempt with no berth is rerolled. The plan's cells become bulkheads, sound deck, rotten plates, bare reef in the ground rooms and deep water where she is flooded; a plate drawn as doubtful is rotten on the plan's chance. The signature POI stands on the plan's anchor. Generation stays an integer draw from the island's seeds, so every peer builds the same ship.

The shipped freighter (`hull_carguero.tres`) SHALL be 24×11 cells: the camp at the bow, on the reef; the galley and the captain's cabin on the north side; the hold on the south; a passage two cells wide down the middle whose fifth to seventh cells are rotten across its whole width; and the flooded engine room astern, open to the sea.

#### Scenario: A ship on every seed
- **GIVEN** island 5 of `wreck_freighter` for each of 40 run seeds
- **WHEN** it is generated
- **THEN** none is the fallback, the ship's cells match her plan, her bow opens on land and her stern on the sea

#### Scenario: Every room can be reached alone
- **GIVEN** a generated shipwreck reef and exactly 1 player on foot at the landing
- **WHEN** the cells they can reach over land, decks and shallows are listed
- **THEN** every cell of the camp, the galley, the cabin, the passage, the hold and the catwalk is among them, and no bulkhead is

### Requirement: Loot in a ship's rooms
A POI's loot row that names a room (`SpawnEntryData.room`) SHALL lie on free cells of that room of the island's ship and nowhere else. A row that names none SHALL lay nothing aboard, and no other POI SHALL stand aboard. On an island without that room the row fits nowhere.

#### Scenario: The galley's nails are in the galley
- **GIVEN** a generated shipwreck reef
- **WHEN** its pick-ups are listed
- **THEN** the nails, the cans, the pot and the sugar lie in the galley, the cloth and the rope in the camp, the binoculars in the captain's cabin, and no other pick-up lies aboard

## MODIFIED Requirements

### Requirement: Shipwreck reef contents
Island `wreck_freighter` SHALL be a generated rocky key (120×72 cells, 1,300–1,700 land cells beside the ship's, a rock shore with a little beach on the west lee, rock and scrub inside) holding four POIs: the freighter's hull (the signature, a ship aground across its east end), the flotsam line, the palms and Ramón's son's raft on the rock shore. The 3×3 camp under the tarp at her bow is the island's only shade. Aboard lie 8 nails, 3 cans of food, the caldero and 1 or 2 sugars (the galley), 2 cloth and a rope (the camp) and the binoculars (the captain's cabin). Driftwood lies on the beach (4) and on the rock shore (2), dry grass in the scrub (2). It offers the raft and one or two of the wreck repair, the fishing boat, the dolphins and the sail. It has no growth row and no shape deal: the same size at any index. Exactly 1 player can build a raft from what it holds and carries every find alone.

#### Scenario: A solo wreck holds a raft and the galley
- **GIVEN** island 5 of `wreck_freighter` generated for a 1-player run, for each of six run seeds
- **WHEN** its pick-ups are counted
- **THEN** every island was accepted, the hull's `poi` line is in its text, its only shaded cells are the camp's 9, nothing lies on the hull's cell, and it holds at least 6 driftwood, 2 inner tubes and 3 rope, and aboard 8 nails, 3 cans of food, the caldero, 2 cloth and the binoculars

#### Scenario: Solo lands under the hull
- **GIVEN** a 1-player run, offline, on a journey whose second island is `wreck_freighter`
- **WHEN** the crossing ends
- **THEN** the ship is drawn over her cells, the camp's 9 cells are shade, and the player picks up the caldero, the cans and the binoculars aboard, alone
