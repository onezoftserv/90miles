## ADDED Requirements

### Requirement: Stay data
A POI MAY name a stay (`PoiData.stay`, a `StayData`): the seconds of holding interact to say yes (`hold_s`), how far a player may be from the chair and keep their word (`within_tiles`), the run flags it waits for (`needs_flags`) and the cells it may stand on, from the POI's cell, in order (`cell_offsets`). The content check SHALL report a stay whose hold or reach is not positive, that waits for no flag, or that has no cell. Solo: read the same with one player.

#### Scenario: Solo, the family's stay is well formed
- **GIVEN** the shipped content and one offline player
- **WHEN** the content check runs
- **THEN** it reports nothing for `casa_de_la_familia`'s stay, and no other POI names one

#### Scenario: A chair that waits for nothing
- **GIVEN** a POI whose stay names no flag
- **WHEN** the content check runs
- **THEN** it reports that POI's stay
