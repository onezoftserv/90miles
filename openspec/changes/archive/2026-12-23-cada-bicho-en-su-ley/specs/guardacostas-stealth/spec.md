## MODIFIED Requirements

### Requirement: The squad leaves
The squad SHALL leave when its 180 s search ends, but never sooner than 60 s after its latest capture. It leaves at once when no free player is left on the island, or when a squall comes. Leaving soldiers walk back to the dinghy, call their give-up line and row out with their captives, and the boat resumes its lap. With 1 player, a squad that caught nobody leaves after 180 s. (Changes docs/BESTIARY.md "Shore squad".)

#### Scenario: A solo player outlasts the squad
- **GIVEN** a solo player hidden away from every search point when a squad lands
- **WHEN** 180 s pass
- **THEN** the soldiers walk back to the dinghy and row out, and the boat resumes its lap

#### Scenario: A late capture holds the squad
- **GIVEN** a host and a client, and a squad that captures the client's player 170 s into its search
- **WHEN** the search time runs out
- **THEN** the squad stays until 60 s after that capture, then leaves

#### Scenario: A squall recalls the squad
- **GIVEN** a squad ashore 40 s into its search
- **WHEN** a squall starts
- **THEN** the soldiers walk back and row out with any captives, and the boat leaves sight

#### Scenario: A captive still being led
- **GIVEN** a soldier leading a caught player to the dinghy, a teammate still free
- **WHEN** a squall sends the squad away
- **THEN** the soldier goes on to the dinghy with them, seats them and rows out with them

### Requirement: The patrol stands off after a capture
After a whole-party capture's outcome, the patrol boats SHALL stay in port for their patrol's `capture_standoff_s` (the patrol boat: 300 s): on the island a restart or a release lands the party on, from its landing; on the island A second capture on one visit sets the party down on, from the scene's end. While a patrol is in port none of its boats is on the island, so nothing laps, shines a light, lands a squad or sees a launch, by day or night. When the time is up each boat comes onto the island as on a fresh island, its horizon warning first: boats held from the island's start roll their chance and count from the patrol's own stream then, so the same boats come as would have; boats that left come back as many as they were. A patrol with no stand-off (0) is never held. The same holds with 1 player.

#### Scenario: Solo restart with the boat in port
- **GIVEN** a 1-player run on the sandbar, captured with the check failing
- **WHEN** the player lands on the sandbar again
- **THEN** no patrol boat is on the island and a launch by day is not seen; 300 s later the boat comes onto the island with its horizon warning, and by day it sees a launch again

#### Scenario: Released onward, the next cay's boats are in port
- **GIVEN** a 1-player run captured on the sandbar with the check passing
- **WHEN** the player lands on the coast cay
- **THEN** none of the coast cay's patrol boats is there until its stand-off ends

#### Scenario: Called while in port
- **GIVEN** one offline player on an island whose patrol is in port
- **WHEN** an informer or a set piece calls the patrol
- **THEN** no boat comes and the time left in port does not change
