# survival-meters (delta: float-breather)

## ADDED Requirements

### Requirement: A float keeps its breather
A player in the water who gives no move direction and holds no interact SHALL be floating for the breather of "Catching your breath", whether the body has no energy or some: the breather SHALL start after its wait and SHALL go on as energy comes back, up to its cap. A move direction in the water (a stroke) SHALL end it, as any energy spent does. A dive SHALL NOT count as floating. Thirst and wetness in the water are unchanged. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, floating with no strength
- **GIVEN** one offline player in deep water with energy 0 and hands off the controls
- **WHEN** 15 s pass
- **THEN** energy is 5

#### Scenario: A stroke ends it
- **GIVEN** a floating player whose breather is running
- **WHEN** they swim for 1 s
- **THEN** the breather has stopped and the swim cost energy

#### Scenario: Under water
- **GIVEN** a player in a dive with no move direction
- **WHEN** 15 s pass
- **THEN** no breather has started
