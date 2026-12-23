## MODIFIED Requirements

### Requirement: The patrol that stops
The set piece `patrol_stops` SHALL stand on an island whose own chain family is one whose patrol lands squads (sandbar, coast, mangrove, reef or rocky key), from island 2, never off the graph, on its own dice with chance 0.25, never at run seed 0. Where it stands, the host SHALL anchor the island's first boat with a squad the first time that boat is on its lap (not alerting, not in port, its dinghy not stolen), no squad is ashore on the island, a living player is on the island, the sun gets through the weather (`direct_sun`: not in fog, not in a squall, not in the hurricane; nor under a norte's closed sky, from its cloud level on) and the day clock is in the DAY phase before 14:00, unless the run already holds the flag `set_piece:patrol_stops:anclada`, which the host reads at that moment and then sets. Every player on the island SHALL read «¡La lancha de la guardia echó el ancla! La tripulación se tiró al agua y Rodríguez se acostó en la proa a coger sol.». The boat stays anchored where it stood until dusk (18:00) unless something wakes it (guardacostas-stealth "A boat at anchor"). Once a stay and once a run. Solo: the one offline player meets it the same way.

#### Scenario: Solo, the anchor
- **GIVEN** one offline player on the coast cay at 09:00, the piece standing and the boat coming onto its lap
- **WHEN** the boat is on its lap
- **THEN** it anchors where it stands, its crew swims round it and the player reads the anchor line

#### Scenario: Too late in the day
- **GIVEN** the piece standing and a boat first on its lap at 15:00
- **WHEN** the day ends
- **THEN** it never anchored that day

#### Scenario: Once a run
- **GIVEN** a run whose boat already anchored on an earlier island
- **WHEN** the piece stands again on a later island and its boat comes onto its lap at 09:00
- **THEN** it does not anchor

#### Scenario: Solo, no sunbathing in a fog
- **GIVEN** one offline player on the coast cay in the morning, in fog, the piece standing and the boat on its lap
- **WHEN** the boat passes, and then the fog lifts before 14:00
- **THEN** it does not anchor and nothing is read while the fog lasts, and it anchors once the sun is out

### Requirement: The drone over the far islands
On an on-graph island whose chain fits the drone's set piece (`the_drone`: the far and final bands, so the storm key, the shipwreck, the last bar and the buoy; content-data "A set piece's place filters"), the drone SHALL come when the piece's roll holds for that island: `chance` 0.1 on dice of its own (the run seed, the island's number in the run and the piece's id), never at run seed 0 and never before its `min_island`, so every peer knows it with no message and no other roll of the island moves. It comes once in the stay, at a moment on dice of its own between 40 and 100 s (data) after the island is furnished; while no player is on the island (every one put to sea, gone by a route or dead) the moment waits, and it waits too while the weather keeps the patrol boats in port (a squall, the hurricane) or blinds a lookout (fog). The host starts its pass then: with those dice it picks the player it comes for among the players out on the island (on their feet, nobody's captive, not taken, not at sea), or the middle of the island when nobody is out, a heading and a turn. The drone flies in along the heading at 2.5 tiles a second (data) to a circle of 5 tiles round that point, circles it for 18 s and flies off along the heading, 28 tiles in and out; every player on the island reads that a US Coast Guard drone has come and the question: wave or hide.

While it flies, a player out in the open (out on the island, on a cell that no roof or dry pit shelters, not swimming or diving) whose place is within 9 tiles (data) of the point under the drone MAY hold interact 1.5 s to wave at it; the prompt offers it only when nothing else is in reach. The first wave held to its end while that holds SHALL be seen: the drone blinks and dips, the host sets the run flag `pescador_dron` (its line: content-data "Flag lines"; what it brings: crossing "The Miami fisherman on the Strait"), and no later wave on that pass does anything. A player who hides or does not wave changes nothing. The drone calls no patrol, lays nothing and moves nothing of the island's. When it has flown off with no wave seen, every player on the island reads that it went north; a player off the island reads neither line. Solo: the one offline player is the one it comes for and waves alone.

#### Scenario: Solo, the wave
- **GIVEN** one offline player on the storm key (island 5), the drone's roll holding there
- **WHEN** its pass starts and the player, standing in the open under it, holds interact 1.5 s
- **THEN** the run flag `pescador_dron` is set and its line shows once

#### Scenario: Under a roof
- **GIVEN** the same player standing on a roofed cell while the drone circles over them
- **WHEN** the prompt is read
- **THEN** no wave is offered, and when the drone has flown off the flag is not set and the line that it went north shows

#### Scenario: The party gone first
- **GIVEN** one offline player on a far island the drone's roll holds for, who leaves the island (to sea, or by a route) before its moment
- **WHEN** its moment comes
- **THEN** it does not come and the player reads nothing of it

#### Scenario: Only the far islands
- **GIVEN** the drone's set piece pinned to stand
- **WHEN** a reef (mid band) and the last bar (final band) are furnished as island 5 and island 6
- **THEN** the reef has no drone and the last bar has one

#### Scenario: One stay in ten
- **GIVEN** 2,000 run seeds and island 5
- **WHEN** the drone's roll is read for each
- **THEN** it holds for 8 to 12% of them, and never at run seed 0

#### Scenario: Its flight
- **GIVEN** a pass started over a point with a heading
- **WHEN** the point under the drone is read through its flight
- **THEN** it starts and ends at least 28 tiles from the point, stays 5 tiles from it for the 18 s circle, and the pass is over after its last second

#### Scenario: Nothing else moves
- **GIVEN** one run seed with the drone pinned to stand and pinned not to stand on island 5
- **WHEN** the island is built and furnished
- **THEN** its rows, POIs, pick-ups and creatures are the same

#### Scenario: Solo, a sky it can see through
- **GIVEN** one offline player on the storm key, the drone's roll holding there and its moment come in fog, in a squall or in the hurricane
- **WHEN** the weather clears
- **THEN** it did not come before, nothing was read of it, and it comes now
