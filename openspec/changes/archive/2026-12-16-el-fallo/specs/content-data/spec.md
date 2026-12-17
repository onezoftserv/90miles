## ADDED Requirements

### Requirement: A POI's sign read effects
`PoiData` SHALL have `sign_read_effects`, an array of `EffectData` the host lands on a player who reads the POI's sign ("A POI's sign rewards its reading"), each under its own `limit`; empty by default, so every POI's sign changes nothing as before. The content check SHALL report a POI with read effects and no sign (an empty `sign_es`), and an empty slot among them. `el_pilote.tres` names +5 Ánimo to the reader (`METER_ADD`, `ACTOR`, `ONCE_PER_RUN`) and the run flag `pilote_leido` (`SET_FLAG`).

#### Scenario: The piling's board in data
- **GIVEN** the content catalog
- **WHEN** `el_pilote` is read
- **THEN** its sign read effects are +5 Ánimo to the reader once a run and the flag `pilote_leido`, and every other POI names none

#### Scenario: Read effects need a sign
- **GIVEN** a POI with read effects and no `sign_es`
- **WHEN** the content check runs
- **THEN** it reports that POI
