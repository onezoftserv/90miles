## MODIFIED Requirements

### Requirement: The patrol that stops
The set piece `patrol_stops` SHALL stand on an island whose own chain family is one whose patrol lands squads (sandbar, coast, mangrove, reef or rocky key), from island 2, never off the graph, on its own dice with chance 0.25, never at run seed 0. Where it stands, the host SHALL anchor the island's first boat with a squad the first time that boat is on its lap (not alerting, not in port, its dinghy not stolen), no squad is ashore on the island, a living player is on the island, the sun gets through the weather (`direct_sun`: not in fog, not in a squall, not in the hurricane; nor under a norte's closed sky, from its cloud level on) and the day clock is in the DAY phase before 14:00, unless the run already holds the flag `set_piece:patrol_stops:anclada`, which the host reads at that moment and then sets. Every player on the island SHALL read «¡La lancha de la guardia echó el ancla! La tripulación se tiró al agua y el capitán se acostó en la proa a coger sol.», which gives nobody's name: they may never have met him. The boat stays anchored where it stood until dusk (18:00) unless something wakes it (guardacostas-stealth "A boat at anchor"). Once a stay and once a run. Solo: the one offline player meets it the same way.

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
