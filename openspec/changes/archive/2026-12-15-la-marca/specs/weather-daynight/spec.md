## ADDED Requirements

### Requirement: The tide mark and the chamber have art
The tide mark SHALL be drawn as its own 16x16 stone, with the waterline and the warning ticks over it. The cave's chamber SHALL be drawn with its own 16x16 floor, dry at low tide and flooded at high tide. The water rising as the turn comes SHALL still be drawn over it. Both SHALL be own work in master palette colours, read from the structures' art data.

#### Scenario: A lone player at the cave
- **GIVEN** one offline player on a reef with a chamber
- **WHEN** the tide turns from low to high
- **THEN** the chamber's floor goes from the dry frame to the flooded one, and the mark's waterline climbs over the stone
