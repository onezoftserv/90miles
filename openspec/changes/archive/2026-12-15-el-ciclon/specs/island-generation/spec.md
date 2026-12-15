## ADDED Requirements

### Requirement: The dune key painter
The `DUNE_KEY` layout rule SHALL be painted from seeded integer steps: the reef's land steps with the chain's numbers make a long, low key with its spine running north and south; the shore within the windward width (3–4 cells) of the coast that faces away from the lee is beach; behind that beach, within the dune width (2–3 cells), the land is dune; the land within the lee width (1–2 cells) of the water anywhere else round the coast is beach; every other land cell is scrub; shallows ring the land (2–3 wide), then deep water. The windward beach is at least 3 cells deep wherever the dune stands behind it, so the dune lies beyond the surge's three rings. Dune and scrub count as land in every check. With exactly 1 player nothing differs.

#### Scenario: A beach, then the dune, then the scrub
- **GIVEN** island 5 of `storm_family` generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its terrain is read
- **THEN** every island was accepted within its attempts with no failure; it holds only deep water, shallows, beach, dune and scrub; its dune lies east of its scrub and at least 4 tiles from the water; and every land cell within 3 tiles of the water is beach or scrub, never dune

### Requirement: Storm key contents
Island `storm_family` SHALL be a generated island (a long key: 64×104 cells, its spine running north and south, 1,500–1,900 land cells, the far end 10–28 s from the landing, the landing on the lee shore, out of the wind's way) with these POIs: the family's house on the lee side at least 4 tiles from the water (the signature: a 3×3 roofed room drawn as a house, Rosita standing at its door, 2 rain cups and 2 coconuts the family shares, laid again each dawn); the casuarina grove on scrub (2 hardwood and 3 dry grass, laid again after a squall); the wreck field on the windward beach (3 driftwood, 1 rope and 1 inner tube, laid again after the hurricane at three times their count); and the reef's flotsam line on the beach. The found pages a reef lays beside its empty raft (the caulking recipe, the son's photo, the uncle's watch) are laid at the wreck field instead, by the same rules, so no page is laid twice in a run. Driftwood lies on the windward beach (6, back after a squall). No palm grove, no fresh-water source other than the house's cups and the rain. It always offers the raft and the raft under sail, and rolls the wreck route at half. It has no growth row and no shape deal: the same island at any index. Exactly 1 player can build a raft from what it holds after the hurricane.

#### Scenario: A solo storm key holds the family and a raft's parts
- **GIVEN** island 5 of `storm_family` generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its POIs and pick-ups are read
- **THEN** each holds the family's house (its 9 cells roofed, every one at least 4 tiles from the water), the casuarina grove, the wreck field and the flotsam line; at least 6 driftwood, 2 inner tubes and 3 rope; and the wreck field's pick-ups refill after the hurricane

#### Scenario: The empty raft's pages on a path with no reef
- **GIVEN** a solo run that takes the mangrove at island 3, the lighthouse at island 4 and the storm key at island 5, with Yunior travelling
- **WHEN** the storm key loads
- **THEN** the caulking recipe, the son's photo and the uncle's watch lie beside the wreck field, each once

#### Scenario: Two hundred keys
- **GIVEN** run seeds 1 to 200 at island 5
- **WHEN** each storm key is generated
- **THEN** none falls back to the fallback island (measured by hand and recorded in the change's design)
