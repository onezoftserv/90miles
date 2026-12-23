## ADDED Requirements

### Requirement: A way off whose carrier has left
Once the carrier of a way off has left the island for good (the hurricane took it, or it sailed without the player), the way SHALL no longer be found by walking where it was, SHALL not be named or shown by anybody who knows the ways off, by a lookout or by a piece of map, and SHALL not appear in the libreta, whether it had been found before or not; nor SHALL the libreta say that there is another way to look for on its account. Every player reads the same. The same holds for exactly 1 player, offline.

#### Scenario: The storm takes the boat before it is found
- **GIVEN** exactly 1 player, offline, on the storm key, who has not seen the family's boat
- **WHEN** the hurricane takes it and the player walks to where it was moored
- **THEN** nothing says to tie it down, the way is not found, and the libreta does not speak of it

#### Scenario: The storm takes a boat already found
- **GIVEN** the family's boat found and written in the libreta
- **WHEN** the hurricane takes it
- **THEN** the libreta no longer lists it
