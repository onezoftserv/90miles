## ADDED Requirements

### Requirement: World objects are drawn from frames
The world objects a player walks up to and uses SHALL each be drawn from a sheet of its own with one still frame per look, built from hand sources by the structure builder and rimmed in the structures' dark outline tones: the fish trap, the drying rack, the bundle, the pot, the Ánimo set pieces, the chest, the domino box, the comité's porch, the bottle's wreck, the buried cache, the manual's stand and pages, the cave's crevice, the rite's flowers and the promise candle. Each picks its look from the state it already shows; the rack and the bundle draw one piece per item up to four. The frame stands on the object's ground line on whole pixels. Drawing never changes the object's state, and the same holds with exactly 1 player, offline.

#### Scenario: A fish trap through a night
- **GIVEN** a fish trap
- **WHEN** it is empty, baited, holds one catch, holds three, and is robbed
- **THEN** it draws `empty`, `baited`, `full`, `full_2` and `robbed`, each a frame of its own sheet

#### Scenario: A rack with fish hung on it
- **GIVEN** a drying rack with four slots
- **WHEN** six pieces of fish are hung on it
- **THEN** it draws the rack and four raw pieces, and four dried pieces once they dry

#### Scenario: A solo player's camp
- **GIVEN** a single offline player, a full trap, a rack with three fish, a locked domino box, a buried cache, a manual page and the bottle's wreck
- **WHEN** they are drawn
- **THEN** each draws a frame of its own sheet and none of their state changes
