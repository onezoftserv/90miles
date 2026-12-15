## ADDED Requirements

### Requirement: A talk state's variants
A dialogue MAY hold several entries of one state name, each with `conditions` and a `priority`. For the player who talks, the host SHALL play the highest-priority entry whose conditions hold for them; an entry with no conditions always holds, a tie goes to the first in the file, and with no player only the plain entries hold. A variant MAY reuse another entry's lines. The host SHALL send the chosen line ids to the talker's peer, as before. Solo alternative: none needed.

#### Scenario: The highest variant that holds
- **GIVEN** a state with a plain entry, a variant for Pescadores at priority 2, a variant for Médicos at priority 1 and another Pescador variant at priority 2 after the first
- **WHEN** a Médico talks, then a Pescador talks, then a player of another background talks, then the state is read with no player
- **THEN** the Médico hears the Médico variant, the Pescador the first Pescador variant, and the other player and the read with no player the plain entry

#### Scenario: Ramón's greeting has one variant
- **GIVEN** Ramón's dialogue
- **WHEN** its `greet` entries are read
- **THEN** there is the plain one and one variant gated by the run flag `rode_with_ramon` (escape-routes "Ramón remembers the trip"), which reuses his two lines about the blue raft

#### Scenario: Every other talk is unchanged
- **GIVEN** any NPC dialogue but Ramón's, none of which has conditions
- **WHEN** its states are played
- **THEN** each plays its only entry, as before
