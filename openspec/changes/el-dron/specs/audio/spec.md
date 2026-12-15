## ADDED Requirements

### Requirement: The drone's buzz
While the drone flies, each peer SHALL play the buzz loop at a level set by the distance from its own player to the point under the drone (full within 6 tiles, nothing beyond 30), heard from the drone's side of the screen; the loop fades out once the drone has flown off or its island goes. The buzz never changes the simulation. Solo: the same for the one player.

#### Scenario: Near and far
- **GIVEN** one offline player and a drone circling 4 tiles from them
- **WHEN** the drone flies off and is 40 tiles away
- **THEN** the buzz was asked at full level, and then at none
