## ADDED Requirements

### Requirement: Pry data
A POI MAY name what a tool pries out of it (`pry` on its data): the item, how many a pull gives, how many pulls a stay, and the kind of target the tool verb table works on. The content check SHALL report pry data with no item, a count or a number of pulls that is not positive, and a kind no tool verb works on. The item is checked as a reference. Adding plates to another POI is a data change.

#### Scenario: The hull's plates load
- **GIVEN** the content catalog
- **WHEN** it loads `pois/casco_carguero.tres`
- **THEN** its plates give `nails`, two a pull, four pulls, on the kind `nail_plate`, and the content check reports no errors

#### Scenario: Unusable plates
- **GIVEN** pry data with no item, no count, no pulls and a kind no tool works on
- **WHEN** the content check runs
- **THEN** it reports four errors

### Requirement: The trail's data
The machete's trail SHALL read its rules from `game/resources/trocha_tuning.tres`: the capability that cuts (CUT_PATH), the ground it cuts (mangrove), the share of a player's speed on a cut cell (0.8), the new cells a tool cuts for each use it loses (10), and the colours it is drawn in. Its checks SHALL report a missing capability, a share outside (0, 1] and a cell count that is not positive.

#### Scenario: The shipped trail
- **GIVEN** the trail's tuning
- **WHEN** it is loaded and checked
- **THEN** it cuts mangrove with CUT_PATH at 0.8, a use every 10 cells, and its checks report nothing
