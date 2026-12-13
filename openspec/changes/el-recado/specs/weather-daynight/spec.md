## ADDED Requirements

### Requirement: Reading the norte ahead
`NorteTuning` SHALL tell the seconds of stay still to go before a norte level comes on an island at a ramp stage for a party size (`seconds_to`): 0 for level 0 or once the stay has reached the level's threshold (with the party stretch), INF on an island before `from_stage` or for a level past the last threshold, and otherwise the level's stretched threshold less the stay. `seconds_to_clouds` gives the same for `cloud_from_level`, and INF when the tuning has no cloud level. They agree with `level_for`: at the returned stay the level has come, and one second before it has not. They change no rule of the game. With exactly 1 player, offline, the same holds.

#### Scenario: Solo before the grey sky
- **GIVEN** the standard tuning (level 2 at 240 s), one player, island 3
- **WHEN** the stay is 100 s
- **THEN** `seconds_to(2, 100, 1, 1)` and `seconds_to_clouds(100, 1, 1)` are 140

#### Scenario: Never on the coast
- **GIVEN** the standard tuning
- **WHEN** the island is at ramp stage 0
- **THEN** `seconds_to(1, 0, 0, 1)` is INF
