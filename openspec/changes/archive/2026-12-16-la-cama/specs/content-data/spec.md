## ADDED Requirements

### Requirement: Bed data
A POI MAY name a bed (`PoiData.bed`, a `BedData`): the seconds of the island's clock a player must sleep in it to be restored (`day_s`), the seconds of holding interact to lie down (`hold_s`), and the run flag set the first time a player of the run has slept a whole day in it (`slept_flag`, empty for none). The content check SHALL report a bed whose day or hold is not positive. A bed changes nothing until its POI stands on an island, for 1 player or for several.

#### Scenario: The family's bed is well formed
- **GIVEN** the shipped content
- **WHEN** the content check runs
- **THEN** it reports nothing for `casa_de_la_familia`'s bed (a day of 720 s, a hold of 1 s, the flag `cama_familia_dormida`), and no other POI names a bed

#### Scenario: A bed with no day
- **GIVEN** a POI whose bed has a day of 0
- **WHEN** the content check runs
- **THEN** it reports that POI's bed
