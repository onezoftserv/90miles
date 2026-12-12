# Spec Delta

## ADDED Requirements

### Requirement: The Strait
The host SHALL build the final crossing's plan as the Strait: a last stretch put in before the reef line, which stays last; a squall when the sky brought none and its warning fits; at least two shark passes; and the cutter's last pass in the last stretch. The HUD SHALL open the final crossing with a line naming what comes. Every other crossing SHALL be left as rolled.

#### Scenario: A lone balsero answers every beat
- **GIVEN** one offline player on the final crossing's raft
- **WHEN** they tie down for the squall and the cutter's sweep and shoo each fin
- **THEN** the crossing ends with the raft whole, nobody caught, and the party lands

#### Scenario: The Strait's plan
- **GIVEN** a rolled final crossing of 120 s
- **WHEN** the host builds the Strait
- **THEN** it lasts 150 s, holds a squall, two shark passes and the cutter's last pass, and its reef line comes last

### Requirement: The Gulf Stream on the final crossing
On the final crossing, every peer SHALL give a vessel with less current of its own the Strait's current, from what it already knows (the session's island keeper). The built drift's rules SHALL apply: riders aboard cut it, a navigator cancels it, and the overshoot costs energy on landing. Swimmers' routes SHALL keep their own.

#### Scenario: A raft in the Stream
- **GIVEN** one offline player aboard a raft on the final crossing
- **WHEN** 10 s pass
- **THEN** the raft has drifted east by the steered share of the Strait's current
