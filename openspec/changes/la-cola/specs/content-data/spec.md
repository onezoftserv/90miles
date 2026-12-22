## ADDED Requirements

### Requirement: A choice that takes time
`ChoiceData` SHALL carry `after_s` (0: at once) with the lines said when the wait starts and when it is due, in both languages, and `SetPieceData` SHALL carry `holds_water_tiles`, the reach within which drinking spots are shut while the piece is open (0: none).

#### Scenario: The queue's data
- **GIVEN** `la_cola` for one offline player
- **WHEN** its files are read
- **THEN** only the choice that asks who is last has a wait, and its words fit the panel in both languages
