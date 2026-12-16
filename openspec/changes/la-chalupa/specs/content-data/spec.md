## ADDED Requirements

### Requirement: The patrol dinghy's data
The patrol dinghy SHALL be data. Its set piece (`set_pieces/patrol_dinghy.tres`): its name and text in Spanish and English, the island context, the sandbar, coast, mangrove, reef and rocky key families as its only place filter (read by the island's family), `min_island` 2, `chance` 0.5, once a run, `placement` POINT, no aura, nothing it lays, no spawns and no choices. Its tuning (`chalupa_tuning.tres`): the set piece (`patrol_dinghy`), the route it offers (`chalupa`), the run flag the theft sets (`set_piece:patrol_dinghy:robada`) and the tiles every soldier must be from the dinghy for it to be left alone (10). Its route (`routes/chalupa.tres`): a SIGHTING route with no requirement, FIXED capacity 4, boarding radius 5, not seen at launch, a BOAT of integrity 120 not beached on arrival, 75 to 90 s, sharks ×0.75, its start effects (the flag; the logbook page to the actor), and two fields any route may use, read for no other route today: `carrier_leaves` (its carrier's going is the host's and every peer's, as a tended carrier's) and `guard_radius_tiles` (it cannot be used while a shore soldier stands within that many tiles of its carrier; 0 never). The patrol's logbook page (`items/bitacora_guardia.tres`) SHALL be a handwritten found text: the logbook presentation, read one entry at a time in order, four entries in formal Spanish and English (official notices keep formal Spanish), +10 Ánimo on a player's first read as every found text, weight 0.1, laid by no island. The dinghy's prompt words, its three lines (where it lies, north, south, east and west, and the guard going back) and the theft's flag line SHALL be HUD text in Spanish and English; Rodríguez's lines are the capture scene's dialogue, and the route has two arrival lines as every route. Solo: data only.

#### Scenario: The patrol dinghy's data loads
- **GIVEN** the game's content
- **WHEN** the dinghy's set piece, tuning, route and logbook page are loaded
- **THEN** the piece fits the five families from island 2 with a chance of 0.5 once a run, the tuning names it, its route and its flag, the route's carrier leaves with its riders and is guarded within 4 tiles, the page has four entries in both languages, and every line has Spanish and English

#### Scenario: Other routes are unchanged
- **GIVEN** every other route
- **WHEN** it is loaded
- **THEN** its carrier is not marked as leaving by this field and it has no guard radius
