## MODIFIED Requirements

### Requirement: The sea is heard to open and to shut
When a line of `open_lines` tells this peer's player that the guard is busy ashore and no boat of the cay sees them set off, their own lure or somebody else's signal fire, this peer SHALL hear `sea_open_id` once, `sea_after_s` later. When the sea is watched again it SHALL hear `sea_shut_id` once, in place of the all-clear of the boat whose squad was away. After the party's own smoke or noise that is also as soon as somebody is seen: the boat's alarm SHALL then be heard alone, or `sea_shut_id` `sea_after_s` later if the boat gives none. At somebody else's signal fire it SHALL be only when the guard watches the sea again, a while after the squad is back aboard (guardacostas-stealth "The guard busy at someone else's fire"), whoever is seen meanwhile: the boat's own call at the squad's return is its all-clear, and `sea_shut_id` is heard with the line that says the sea is watched. What was not heard to open SHALL NOT be heard to shut, and the boat's own call is heard then. A line of the notice row that is not shown, because a screen is over the run or the player is off the island, SHALL open nothing. The line of somebody else's signal fire waits under a sign that is being read, and SHALL be heard at once. Once the player is off the island, nothing more of it SHALL be heard. Like all the sounds of this change, it SHALL write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Solo, smoke draws the squad away
- **GIVEN** one offline player whose fire burns far from their raft
- **WHEN** the squad goes ashore after it, and is back aboard having found nobody
- **THEN** `patrol_alert`, `sea_open` and `sea_shut` are heard, once each and in that order, and `patrol_calm` is not

#### Scenario: Solo, seen
- **GIVEN** one offline player who heard the sea open
- **WHEN** the boat gives the alarm because it saw them
- **THEN** `patrol_alert` is heard, and `sea_shut` is not

#### Scenario: Solo, a fire beside the raft
- **GIVEN** one offline player whose fire burns beside their raft
- **WHEN** the squad goes ashore after it and comes back
- **THEN** only `patrol_alert` and `patrol_calm` are heard

#### Scenario: Solo, somebody else's signal fire
- **GIVEN** one offline player who heard the sea open because the squad went to somebody else's fire
- **WHEN** a soldier sees them, and later the squad is back aboard
- **THEN** nothing is heard to shut at the sighting, `patrol_calm` is heard as the squad is back, and `sea_shut` once, 20 s later, with the line

#### Scenario: Solo, the words were covered
- **GIVEN** one offline player with a screen over the run as the squad goes ashore after their smoke
- **WHEN** they close it, and the squad is back aboard
- **THEN** `patrol_alert` and `patrol_calm` are heard, and neither `sea_open` nor `sea_shut`

#### Scenario: Solo, another boat
- **GIVEN** one offline player on a cay with two boats, one of them drawn away
- **WHEN** the other one gives its all-clear
- **THEN** `patrol_calm` is heard, and `sea_shut` only when the squad of the first is back

#### Scenario: By two ways
- **GIVEN** a guest whom the line and the call of the boat reach some frames apart, the line first
- **WHEN** the sea is watched again
- **THEN** one sound is heard: `rowed_off` if a friend is aboard, and else `sea_shut`
