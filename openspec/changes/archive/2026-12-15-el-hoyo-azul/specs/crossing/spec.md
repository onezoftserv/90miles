# Spec Delta

## ADDED Requirements

### Requirement: The outboard
A raft fitting that sets `VESSEL_MOTOR_SHARE` (the *Fuera de borda*: 1 outboard and 2 rope, 20 s at the raft) SHALL push the raft over the first stretch of its crossing: when a crossing starts with it, the host cuts that crossing's plan by the fitting's share (0.35) by the rule of "The tow" (its stretch never comes, every later beat comes that much sooner, a squall keeps its time, and a crossing too short to cut loses its worst beat instead), before any peer receives it. Then the motor is spent: the fitting is not on the crossing's raft, its result or the next island's raft. A tow and a motor on the same crossing both cut it, the tow first. An outboard brought within reach of the raft's fitting job goes into it as a heavy find does (player-movement "Delivering a heavy find"). Clients never roll or change a plan. One offline player's crossing is pushed by the same rule.

#### Scenario: Solo, the motor pushes the first stretch
- **GIVEN** one offline player whose raft has the *Fuera de borda*, and a rolled plan 200 s long with beats at 40 s, 100 s and 160 s and no squall
- **WHEN** the crossing starts
- **THEN** the plan is 130 s long with beats at 30 s and 90 s, and the crossing's raft has no motor

#### Scenario: The motor is spent
- **GIVEN** a raft that crossed with the *Fuera de borda*
- **WHEN** it is beached on the next island and launched again
- **THEN** it has no motor and that crossing's plan is as rolled

#### Scenario: The tow and the motor
- **GIVEN** a run holding the boatman's tow flag and a raft with the *Fuera de borda*, and a rolled plan 200 s long
- **WHEN** the crossing starts
- **THEN** the plan is 200 × 0.65 × 0.65 = 84.5 s long and the tow flag is spent
