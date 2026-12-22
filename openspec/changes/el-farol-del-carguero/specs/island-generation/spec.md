## ADDED Requirements

### Requirement: The freighter's lamp
A ship's lamp SHALL hang in the freighter's captain's cabin, dark. A player carrying a fuel jug lights it by holding interact 6 s; a full jug burns the whole night and it cannot be put out. Without a jug its prompt says it needs fuel. The first moment it burns in a lit phase the host sets the run flag `pescador_farol`, and the Miami fisherman meets the run on the Strait. One offline player does it all alone.

#### Scenario: Solo, seen at night
- **GIVEN** one offline player who lit the lamp by day
- **WHEN** night falls
- **THEN** the cabin has light, they read that a boat flashed its lights, and the last crossing has the fisherman in place of the last cutter

#### Scenario: No jug
- **GIVEN** one offline player at the lamp with no fuel jug
- **WHEN** they press interact
- **THEN** nothing happens, and the prompt says it needs fuel
