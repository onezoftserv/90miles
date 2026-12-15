## ADDED Requirements

### Requirement: A bed in a house
When an island is furnished, every peer SHALL stand a bed on the cell of each standing POI whose data names one, after that POI's other fittings, named `Bed_<poi id>`. The family's house names one, so on every storm key with the family a bed stands on the house's middle cell, under its roof. It is drawn as a cot under a mosquito net, with the net down while any player sleeps in it on that peer's copy. The resort's hotel has no house and stands no bed, and no other POI names one. Its prompt reads "[E] Acostarse en la cama de la familia" ("[E] Lie down in the family's bed"), hidden while its player cannot lie down at all (dead, downed, captive, away, or already in it). Adding a bed to another POI is a data change. Solo and co-op stand the same bed.

#### Scenario: The family's bed
- **GIVEN** a 1-player run, offline, landed on island 5 `storm_family` with the family
- **WHEN** the island is furnished
- **THEN** the session holds `Bed_casa_de_la_familia` on the house's middle cell, which is under the island's roof

#### Scenario: No bed at the hotel
- **GIVEN** a 1-player run, offline, landed on a storm key that drew the resort
- **WHEN** the island is furnished
- **THEN** the session holds no bed
