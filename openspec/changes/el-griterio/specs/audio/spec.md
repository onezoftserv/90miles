# Spec Delta

## ADDED Requirements

### Requirement: People and places are heard
Each peer SHALL play, from the state it already holds: the swell's call once as it is called, panned toward its side, and its crash once as it lands, with a splash if this peer's player was swept; a person's voice, at their own pitch and placed by distance and side, each time their call is shown, if their `NpcData` names a call sound; a boatman's motor once as it catches; a bell for each flower and for the cross laid at a rite point; a crackle as the scrub starts to smoulder and a louder one as it flares; a creature's voice as its voice count grows; and, on the peer that asked, a coin clink for a trade taken or given and the refuse sound for any other answer. The first state seen of anything only seeds. Every id SHALL be a one-shot of the standard sound bank.

#### Scenario: A swell from the east
- **GIVEN** one player riding a raft with a swell from the east at 20 s
- **WHEN** the crossing runs past 20 s
- **THEN** `swell_call` is played once from the right, then `swell_crash` once

#### Scenario: Two people call out
- **GIVEN** a solo run with Fefa 3 tiles east and Garrido 3 tiles west of the player
- **WHEN** each of their calls is shown
- **THEN** `voice_call` is played twice, Fefa's from the right at her pitch and Garrido's from the left at his lower pitch

#### Scenario: A trade
- **GIVEN** a solo player at a trade panel
- **WHEN** the trade is taken, then given, then refused as short
- **THEN** `trade_done`, `trade_done` and `refuse` are played, unplaced

#### Scenario: Far off or silent
- **GIVEN** Papo, who has no call sound, beside the player, and Eusebio beyond the hearing distance
- **WHEN** both calls are shown
- **THEN** nothing is played

### Requirement: The new cues never change the simulation
The cues SHALL write nothing to the session, its bodies, its people or its keepers, add no synced property or RPC and draw no random number.

#### Scenario: Reading only
- **GIVEN** Fefa beside the solo player
- **WHEN** her call is shown and the cues run five times
- **THEN** the player's place and hers are what they were
