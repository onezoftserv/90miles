## ADDED Requirements

### Requirement: Fog
Fog (`neblina`) SHALL be a phase-roll weather of the dawn and night phases, weighed by chain family: 1 in 10 on the coast cay, 1 in 3 on the mangrove, 1 in 5 on the reef and the rocky key, 1 in 4 on the lighthouse key and the shipwreck, and never on the sandbar, the storm key, the final approach or with no island known. It SHALL be warned 15 s, last 120 s and give way to calm. The same holds with exactly 1 player.

#### Scenario: When and where it rolls
- **GIVEN** the shipped weather
- **WHEN** the dawn and night rolls are weighed on a reef, on the mangrove and on the sandbar
- **THEN** fog's chance is 1 in 5, 1 in 3 and none, and in the day and dusk rolls it is none everywhere

### Requirement: What fog hides
While fog holds, no creature SHALL use sight: no searchlight is on, and no boat or soldier spots a player, a light, a flare or a launch by sight. It SHALL NOT count as a clear sky, binoculars see nothing through it, heat does not rise, and neither the solar still nor the drying rack counts its sun. The player says one line when it starts. The same holds with exactly 1 player.

#### Scenario: One offline player's still in the fog
- **GIVEN** one offline player's still and drying rack in the sun
- **WHEN** fog comes in
- **THEN** neither counts sun until it lifts

### Requirement: Fog on screen
Each peer SHALL draw the fog round the body it watches: through the warning, grey creeps in from the screen's edges; while it holds, only the weather's `visibility_tiles` (8) are clear; over its last 8 s it opens again. A weather warned while the fog holds leaves it closed until that weather starts. It draws in the tinted world, over the actors and under the HUD, and changes nothing in the simulation. A peer that joins in fog sees it as the others do.

#### Scenario: One offline player sees it come and go
- **GIVEN** one offline player in the calm
- **WHEN** fog is warned, holds and ends
- **THEN** the grey is half closed half way through the warning, closed to 8 tiles while it holds, half open 4 s before its end and gone after it
