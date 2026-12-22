## ADDED Requirements

### Requirement: The fisherman's diesel
While the Miami fisherman's boat is on the sea of the crossing a peer rides, that peer SHALL hear its motor on a loop of its own (`pesquero_motor`), louder the nearer he is and from the side he is on, and silent once he is gone. It SHALL never play on the patrol's loop. Solo: one offline player hears the same.

#### Scenario: Solo, heard from his side
- **GIVEN** one offline player on a Strait with the fisherman's beat
- **WHEN** he comes, tows and leaves
- **THEN** his motor is heard from the west, then loudest, then from the east, then not at all
