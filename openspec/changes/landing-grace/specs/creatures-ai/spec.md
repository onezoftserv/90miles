# Spec Delta

## ADDED Requirements

### Requirement: Landing grace
A night raid's warning SHALL NOT start sooner than `landing_grace_s` (150 s, `threat_tuning.tres`) after the island was set up for the party. When night falls, or when the island is set up during a raid phase, the wait before the warning SHALL be the longer of the delay rolled from the run's raid stream (island-threats "Night raid") and what is left of the grace. The roll SHALL still be drawn, so a seed's later raids are unchanged. An island set up again after a capture counts its grace anew. A grace of 0 leaves the rolled delay alone. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo night landing
- **GIVEN** a 1-player run, offline, whose player lands on island 2 at night
- **WHEN** 149 s pass, then 1.5 s more
- **THEN** no warning has started after the 149 s, and the warning has started after the rest

#### Scenario: Long on the island
- **GIVEN** a party that has been on the island 200 s
- **WHEN** night falls
- **THEN** the wait before the warning is the rolled 20 to 60 s

#### Scenario: Part of the grace left
- **GIVEN** a party that has been on the island 120 s
- **WHEN** night falls
- **THEN** the wait before the warning is at least 30 s and at most 60 s
