## ADDED Requirements

### Requirement: The chair on the family's porch
A POI whose data names a stay SHALL stand an empty chair beside it on every peer, on the first of its listed cells that is dry open ground with nothing on it. The storm key's family's house names one; the resort has no family and no chair. The chair SHALL offer nothing until the run holds every flag its data asks for: the hurricane has passed (`huracan_paso`) and a player of the run has slept a day in the family's bed (`cama_familia_dormida`). Then it SHALL offer any living, standing, free player on the island "Quedarte a vivir aquí (se acaba el viaje)", a 4 s hold, so nobody ends a run by a stray press. Solo: one player's hold ends the run.

#### Scenario: Solo, closed until the storm and the bed
- **GIVEN** one offline player at the chair while the hurricane is warned
- **WHEN** the hurricane passes and later they sleep a day in the bed
- **THEN** the chair offers nothing before the storm has passed, nothing between the two, and the stay after both

#### Scenario: Open ground on every key
- **GIVEN** the storm keys of run seeds 1 to 100
- **WHEN** each is laid
- **THEN** the chair stands beside the house on dry open ground a player can walk to from the landing

#### Scenario: Never forced
- **GIVEN** one offline player standing by the open chair
- **WHEN** they do not hold interact on it
- **THEN** the run goes on and every route off the key works as before
