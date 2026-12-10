# Spec Delta

## ADDED Requirements

### Requirement: Raid crabs and lamp light
While `threat_tuning.tres` says `lights_hold_raiders`, a lit light with a crab radius (a chismosa or torch in hand or set down, a burning flare) SHALL hold the night raid's crabs as a lit fire's light does: no raider steps into the radius or deeper into it, a raider that finds itself inside leaves, food lying within the radius plus 1.5 tiles is not taken, and a player inside it is sheltered. With `lights_hold_raiders` false the raid ignores lamps. A lone player with a lamp is as safe as one by a fire.

#### Scenario: Solo holds a lamp through a raid
- **GIVEN** one offline player carrying 2 coconuts, standing in a chismosa's light, and one released raider 13 tiles away
- **WHEN** 50 s pass
- **THEN** the raider was never closer to the lamp than 3 tiles, and the player was neither bitten nor robbed

#### Scenario: The data switch
- **GIVEN** the same with `lights_hold_raiders` false
- **WHEN** 30 s pass
- **THEN** the player has been bitten
