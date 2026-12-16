## ADDED Requirements

### Requirement: The signal fire's data
The signal fire SHALL be data. Its set piece (`set_pieces/others_fire.tres`): its name and text in Spanish and English, the island context, the sandbar, coast, mangrove, reef and rocky key families as its only place filter (read by the island's family), `min_island` 2, `chance` 0.2, once a run, `placement` POINT, no aura, nothing it lays, no spawns and no choices. Its tuning (`humareda_tuning.tres`): the set piece it lights (`others_fire`), the run flag it sets when lit (`set_piece:others_fire:lit`), the window after the island is furnished in which it is lit (30 to 90 s), the seconds it burns (420), the tiles from the open sea within which it stands (2), the seconds after the lighting at which the patrol is brought sooner (45) and the tiles from the fire beyond which a launch goes unseen while the guard is busy with it (12). Its seven lines (the smoke to the north, south, east and west; the guard busy; the guard watching the sea again; out before it was seen) SHALL be HUD text in Spanish and English. Solo: data only.

#### Scenario: The signal fire's data loads
- **GIVEN** the game's content
- **WHEN** the signal fire's set piece and tuning are loaded
- **THEN** the piece fits the five families from island 2 with a chance of 0.2 once a run, the tuning names it and its flag, and every line has Spanish and English

## MODIFIED Requirements

### Requirement: A set piece's place filters
A set piece's place filters SHALL be read where a set piece is stood on a generated island: it fits a chain when the chain's family is among its chain families or the chain's id among its chain ids (with both lists empty, any chain), and the chain's distance band is among its bands (an empty list, any band). An island with no chain (a drawn island) fits only a set piece with no filter. A set piece whose keeper reads the island's own family instead (the layout's `chain_family`, which a drawn island has too: the signal fire) fits any island, drawn or generated, whose family is among its chain families (an empty list, any family); its chain ids and bands are then not read. Solo: read the same.

#### Scenario: The drone fits the far islands
- **GIVEN** the drone's set piece
- **WHEN** it is fitted to the storm key, the last bar, the reef and no chain
- **THEN** it fits the storm key and the last bar only

#### Scenario: Families or ids
- **GIVEN** a set piece listing the reef's family and the lighthouse chain's id, with no band
- **WHEN** it is fitted to the reef, the lighthouse and the storm key
- **THEN** it fits the reef and the lighthouse only

#### Scenario: Read by the island's family
- **GIVEN** the signal fire's set piece
- **WHEN** it is read by the family of the drawn coast cay, the drawn sandbar, a reef, the lighthouse and the storm key
- **THEN** it fits the coast cay, the sandbar and the reef only
