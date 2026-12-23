## MODIFIED Requirements

### Requirement: The tide mark and the chamber have art
The tide mark SHALL be drawn as a staff of its own, taller than a person, standing on its cell and sorted among the people by its feet, with the waterline climbing its painted face and the warning ticks beside it. The cave's chamber SHALL be drawn with its own 16x16 floor, dry at low tide and flooded at high tide. The water rising as the turn comes SHALL still be drawn over it. Both SHALL be own work in master palette colours, read from the structures' art data.

#### Scenario: A lone player at the cave
- **GIVEN** one offline player on a reef with a chamber
- **WHEN** the tide turns from low to high
- **THEN** the chamber's floor goes from the dry frame to the flooded one, and the mark's waterline climbs its staff

#### Scenario: A lone player beside the staff
- **GIVEN** one offline player on a reef with a tide mark
- **WHEN** they walk past its north side and then past its south side
- **THEN** they are drawn behind the staff and then in front of it, and nothing of it blocks them
