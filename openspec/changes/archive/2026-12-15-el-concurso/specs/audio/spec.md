## ADDED Requirements

### Requirement: The radio contest's music
While the contest is on the air, each peer SHALL play the contest's loop at a level set by the distance from its own player to the radio in the cave mouth (full within 4 tiles, nothing beyond 20), heard from the radio's side of the screen; the loop fades out once the show is over or its island goes. The loop is our own: a small speaker's music over static, with no song quoted, no station named and nobody speaking. The music never changes the simulation: no creature, patrol or soldier hears it. Solo: the same for the one player.

#### Scenario: Near and far
- **GIVEN** one offline player 2 tiles from the radio while the show is on the air
- **WHEN** they walk to 12 tiles from it, and then the show is over
- **THEN** the music was asked at full level, then at half, then at none
