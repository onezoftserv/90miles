## MODIFIED Requirements

### Requirement: Taken captives
When the squad leaves with captives, or the cutter rams a vessel, while a free player is left, each captive SHALL be taken: out of play like a rider waiting on the next shore (hidden, unhurt, meters frozen), with every item gone except keepsakes, and with their secret items laid on the landing beach (for a rammed rider, the beach of the island they left). A taken captive has left the island for Split parties. A player a squad rowed away SHALL be set ashore again on that island 60 s later (data), on every peer: on a landing cell nobody stands on, in play and free, with the bag they were left, thirst at least 70 and hunger at least 50 (data), and, the first time that player is set ashore on that island, a jabita of 2 milordos and 1 compote (data). The host waits past that time while no free, connected player is on the island, while a squad is out or a raid is warned or marching there, and while the taken player is disconnected. The others read that they were taken; until they are back their own HUD counts the time left; when they are back, everybody reads it. If the party leaves first they land with it on the next island loaded, as a rammed rider always does, and they join a later whole-party capture. No landing SHALL leave a player captive. Solo never gets here: a lone rider rammed is a whole-party capture. (Changes docs/BESTIARY.md "Shore squad".)

#### Scenario: Taken, and back on the next island
- **GIVEN** a host and a client, the client's player taken with a knife, 2 rope and the Foto de la familia keepsake
- **WHEN** the host's player crosses to the coast cay within those 60 s
- **THEN** both players land on the coast cay, and the client's player holds only the Foto

#### Scenario: The compass stays behind
- **GIVEN** a host and a client, the client's player sitting captive with the broken compass
- **WHEN** the squad leaves and takes them
- **THEN** the compass lies on the landing beach on the host, and every peer sees it there

#### Scenario: The island empties
- **GIVEN** a 2-player run whose first player waits on the coast cay's shore, and whose second player is taken on the sandbar
- **WHEN** the squad has left
- **THEN** the coast cay loads, and both players land on it

#### Scenario: Rammed while a teammate is ashore
- **GIVEN** a host and a client, the client's player rammed with rope and the broken compass while the host's player is on the island
- **WHEN** the host's player later crosses
- **THEN** no scene played at the ram, the compass was laid on the beach left behind, and the client's player lands on the next island free, without the rope

#### Scenario: No gas for the transfer
- **GIVEN** a host and a client, the client's player rowed away with 2 rope 60 s ago, the host's player on their feet on the island and no squad out
- **WHEN** the time is up
- **THEN** both peers show the client's player on the landing beach, in play, without the rope and with 2 milordos and a compote, and both read that they are back

#### Scenario: One jabita an island
- **GIVEN** a player who has been set ashore once on this island
- **WHEN** they are rowed away and set ashore there again
- **THEN** they come back with an empty bag; on another island they are given a jabita again

#### Scenario: Nobody to come back to
- **GIVEN** a 3-player run on one island: one player waits on the next shore, one is downed, and one was rowed away more than 60 s ago
- **WHEN** nothing changes
- **THEN** the player rowed away stays out of play, and is set ashore once the downed player is back on their feet

#### Scenario: One player alone
- **GIVEN** a solo run
- **WHEN** a soldier captures the player
- **THEN** it is a whole-party capture and `la_captura` plays, and nobody is rowed away or waits

### Requirement: Boat chase at sea
A boat in sight that spots a swimmer SHALL leave its lap and chase them at twice the base swim speed (6 tiles/s) through deep water only. After 2 s within 1 tile it hauls them aboard, which captures them; nobody can free them there, so 10 s later (data) they are taken, if somebody is still free, while the boat goes on with its search or lap. The chase breaks when the swimmer dives, reaches shallows or land, or gets 10 tiles away; the alert then searches as usual, and a swimmer who reached land brings the squad. With 1 player a haul is a whole-party capture.

#### Scenario: Solo swimmer hauled aboard
- **GIVEN** a solo player swimming in deep water 6 tiles from a boat in sight, by day
- **WHEN** they keep swimming in the open sea
- **THEN** the boat closes in at 6 tiles/s, hauls them aboard after 2 s within 1 tile, and `la_captura` plays at once

#### Scenario: Into the shallows
- **GIVEN** a swimmer chased by a boat, 2 tiles from the shallows
- **WHEN** they reach shallow water
- **THEN** the boat stops at the edge of the deep water, the chase breaks and nobody is hauled aboard

#### Scenario: Under the boat
- **GIVEN** a solo swimmer chased by a boat at night
- **WHEN** they dive
- **THEN** the chase breaks, and the light sweeps round where they dived

#### Scenario: Ashore with the boat behind
- **GIVEN** a swimmer chased by a boat
- **WHEN** they reach land before being hauled aboard
- **THEN** the boat lands its squad, with the place they came ashore as the last known position

#### Scenario: Not kept aboard for the whole lap
- **GIVEN** a host and a client, the client's player hauled aboard a boat in sight and the host's player free ashore
- **WHEN** 10 s have passed
- **THEN** the client's player is taken, and the 60 s until they are set ashore begin
