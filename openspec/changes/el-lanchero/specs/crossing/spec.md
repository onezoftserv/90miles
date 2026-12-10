# Spec Delta

## ADDED Requirements

### Requirement: The tow
When a crossing starts and the run holds a boatman's tow flag, the host SHALL spend the flag and change that crossing's plan before any peer receives it: the plan's length loses the boatman file's `tow_cut` share from its start, every beat that fell in that stretch never comes, and every later beat comes that much sooner. A squall and its warning keep their own times, and a moved beat that would fall inside the squall's blow is dropped. If the cut would leave the crossing shorter than the file's `tow_min_left_s`, the length stays and the plan instead loses its worst beat: the shark pass, else the first debris, else the first rock that is not the reef line. Without the flag the plan is unchanged. Clients never roll or change a plan. A lone player's crossing is towed by the same rule.

#### Scenario: Solo is towed over the first stretch
- **GIVEN** one offline player who fixed the motor, and a rolled plan 200 s long with beats at 40 s, 100 s and 160 s and no squall
- **WHEN** the crossing starts with `tow_cut` 0.35
- **THEN** the plan is 130 s long with beats at 30 s and 90 s, and the tow flag is spent

#### Scenario: A short crossing loses its worst beat
- **GIVEN** a plan 80 s long with a shark pass and two rocks
- **WHEN** it is towed with `tow_min_left_s` 60
- **THEN** it is still 80 s long and has no shark pass

#### Scenario: One tow
- **GIVEN** the tow was spent on a crossing
- **WHEN** the next crossing starts
- **THEN** its plan is as rolled

#### Scenario: No tow
- **GIVEN** a run that never fixed the motor
- **WHEN** a crossing starts
- **THEN** its plan is as rolled
