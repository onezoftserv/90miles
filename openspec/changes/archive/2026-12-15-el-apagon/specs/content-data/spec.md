## ADDED Requirements

### Requirement: Generator data
A POI MAY name a generator (`PoiData.generator`, a `GeneratorData`): the fuel item a start pours in, the seconds of running each use of it gives, the start and fix holds, the POI its light stands on, its light kind, and the set piece that cuts it. The content check SHALL report a generator whose fuel item is no item or has no uses, whose seconds per use are not positive, whose light kind is missing or lights nothing, whose light's POI is no POI, or whose set piece is no set piece, does not anchor at the generator's POI or has no `LIGHTS_OUT` start effect.

#### Scenario: The shed's generator loads
- **GIVEN** the content catalog
- **WHEN** it loads `pois/planta_electrica.tres` and `set_pieces/el_apagon.tres`
- **THEN** the shed names a generator fed by the fuel jug, lighting the hotel, cut by the apagón, and the content check reports no errors

#### Scenario: A generator cut by a piece that does not cut it
- **GIVEN** a generator whose set piece has no `LIGHTS_OUT` start effect
- **WHEN** the content check runs
- **THEN** it reports the generator
