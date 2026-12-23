## MODIFIED Requirements

### Requirement: The guard sees the cliff fire
The coast guard SHALL see a beacon (escape-routes "The cliff fire calls the fishing boat") once beacons have burned 20 s of the night in all on an island. Night seconds count while at least one burns, and a beacon put out keeps its seconds. The host then sets the run flag `candela_farallon_vista`, once a stay; every player reads its line once. The party's next launch SHALL meet the cutter as after a passing boat's report, and spend the flag. Solo: the one player reads it and meets the cutter.

#### Scenario: Solo, burned into the night
- **GIVEN** exactly one offline player on a rocky key with a beacon lit at 19:50
- **WHEN** the clock reaches 20:40, twenty seconds into the night
- **THEN** the run flag `candela_farallon_vista` is set, the player reads "Esa candela en el farallón se ve desde Cayo Hueso…" once, and their next launch meets the cutter and clears the flag

#### Scenario: Hailed before the guard sees it
- **GIVEN** the same player with a beacon lit at 19:50
- **WHEN** they hail the fishing boat at 20:15 and it carries them off by a heading with no `lancha` ("The price of a heading" of `crossing`)
- **THEN** no flag is set and the crossing has no cutter its act does not list

#### Scenario: A beacon by day
- **GIVEN** a beacon burning from 08:00 to 18:00
- **WHEN** the day ends
- **THEN** no flag is set

#### Scenario: Put out and lit again
- **GIVEN** a beacon that burned 15 s of the night and was put out
- **WHEN** another beacon burns 5 s more of the same night
- **THEN** the flag is set
