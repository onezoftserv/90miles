## MODIFIED Requirements

### Requirement: Fog on screen
Each peer SHALL draw the fog round the body it watches: through the warning, grey creeps in from the screen's edges; while it holds, only the weather's `visibility_tiles` (8) are clear, or for a body on a crossing by a heading with `neblina` the 5 or 4 of "Through the fog" (`crossing`); over its last 8 s it opens again. A weather warned while the fog holds leaves it closed until that weather starts. It draws in the tinted world, over the actors and under the HUD, and changes nothing in the simulation. A peer that joins in fog sees it as the others do.

#### Scenario: One offline player sees it come and go
- **GIVEN** one offline player in the calm
- **WHEN** fog is warned, holds and ends
- **THEN** the grey is half closed half way through the warning, closed to 8 tiles while it holds, half open 4 s before its end and gone after it

#### Scenario: Solo, closer at sea
- **GIVEN** one offline player who leaves island 3 by a heading with `neblina` in the calm
- **WHEN** the raft is at sea, and then as they land with some of the fog left
- **THEN** 5 tiles are clear round them at sea and 8 on the beach
