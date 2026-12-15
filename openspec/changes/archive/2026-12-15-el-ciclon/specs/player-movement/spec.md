## ADDED Requirements

### Requirement: The hurricane's wind
While the hurricane blows (weather-daynight "Hurricane boss"), every player who is exposed SHALL be pushed downwind by the hurricane's wind (1 tile a second, from the east toward the west), added to the velocity of their own movement on land and in the water, in every posture and whether or not they move; a player is exposed unless they stand on a roofed cell or in a pit that is not under water, or are downed, a captive, dead, aboard a vessel or riding a crossing. The push does not move a player into anything their own movement could not step into. The host applies it in its simulation of every player, and each client applies the same push to its own predicted player from the synced weather, the island's ground and the synced pits, so the owner's prediction agrees with the host. With exactly 1 player, offline, the lone player is pushed by the same rule.

#### Scenario: Solo leans into the wind
- **GIVEN** one offline player standing still on open scrub when the hurricane is blowing
- **WHEN** a second passes
- **THEN** they have moved about one tile west; walking east they make about three tiles in a second, walking west about five

#### Scenario: A pit holds them
- **GIVEN** one offline player standing in a pit on dry dune while the hurricane blows
- **WHEN** a second passes
- **THEN** they have not moved

#### Scenario: The client's prediction agrees
- **GIVEN** a host and a client on the storm key while the hurricane blows, the client standing still on open sand
- **WHEN** two seconds pass
- **THEN** the client's predicted position and the host's position for that player differ by no more than the movement sync's usual tolerance
