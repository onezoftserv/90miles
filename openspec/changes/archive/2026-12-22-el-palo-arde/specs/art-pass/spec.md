# art-pass delta

## ADDED Requirements

### Requirement: What a bolt leaves at sea
A bolt of a crossing's squall that falls on a mast with its sail up SHALL be seen to burn it: flames along the yard for `LightningTuning.sea_fire_s` seconds, then smoke for `sea_smoke_s`, and from the end of the flames black rags on a charred yard in place of the torn sail. A sail torn by the squall's blow alone SHALL stay torn rags. A bolt on a mast whose sail is down SHALL leave smoke only. A bolt in the water SHALL throw up a column that falls back into a ring and is gone within a second, drifting as the sea does. Every peer draws it from the bolt it is told of, and nothing is sent for it. Drawing only. With exactly 1 player, offline, it is the same.

#### Scenario: Solo, a sail left up
- **GIVEN** one offline player on a raft whose sail is set when the squall's first bolt falls
- **WHEN** the crossing goes on for 14 seconds
- **THEN** the yard burns for 7, smokes for 6 with black rags hanging, and then only the rags are left

#### Scenario: Solo, a sail lowered in time
- **GIVEN** one offline player who furls the sail between a bolt's mark on the mast and its fall
- **WHEN** it falls
- **THEN** the mast smokes, nothing burns and the furled sail is drawn whole

#### Scenario: Solo, a bolt in the sea
- **GIVEN** one offline player on a raft with no sail in a squall
- **WHEN** a bolt falls in the water
- **THEN** a column of water stands where it fell and is gone within a second
