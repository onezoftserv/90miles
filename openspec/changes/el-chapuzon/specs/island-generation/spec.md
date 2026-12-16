## ADDED Requirements

### Requirement: The patrol that stops
The set piece `patrol_stops` SHALL stand on an island whose own chain family is one whose patrol lands squads (sandbar, coast, mangrove, reef or rocky key), from island 2, never off the graph, on its own dice with chance 0.25, never at run seed 0. Where it stands, the host SHALL anchor the island's first boat with a squad the first time that boat is on its lap (not alerting, not in port, its dinghy not stolen), no squad is ashore on the island, a living player is on the island and the day clock is in the DAY phase before 14:00, unless the run already holds the flag `set_piece:patrol_stops:anclada`, which the host reads at that moment and then sets. Every player on the island SHALL read «¡La lancha de la guardia echó el ancla! La tripulación se tiró al agua y Rodríguez se acostó en la proa a coger sol.». The boat stays anchored where it stood until dusk (18:00) unless something wakes it (guardacostas-stealth "A boat at anchor"). Once a stay and once a run. Solo: the one offline player meets it the same way.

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

### Requirement: Robbing the anchored boat
While the boat is anchored and not yet robbed, a player who can act, is no captive and swims or floats at the surface within 1.5 tiles of its stern (2.5 tiles behind its centre) SHALL be offered *Registrar la lancha* (2 s). When the hold completes the host SHALL give the holder the piece's contents (a flare and a life vest), all or nothing, set the run flag `set_piece:patrol_stops:robada`, offer the stern no more on any peer, and the holder reads «Te llevaste de la lancha una bengala y un chaleco salvavidas.». With no room for all of it nothing is taken and only the holder reads «No tienes dónde cargar lo de la lancha.». A player under water (diving) is not offered it. Solo: the one player robs it the same way.

#### Scenario: Solo, the theft unseen
- **GIVEN** one offline player who dived to the stern and surfaced while every swimmer was more than 3.5 tiles away
- **WHEN** they hold *Registrar la lancha* for 2 s and stay unseen
- **THEN** they carry a flare and a life vest, the run holds `set_piece:patrol_stops:robada` and the stern offers nothing more

#### Scenario: No room
- **GIVEN** a player at the stern whose bag cannot take the life vest
- **WHEN** their hold completes
- **THEN** nothing is taken and they read «No tienes dónde cargar lo de la lancha.»

#### Scenario: Not from under water
- **GIVEN** a player diving beside the stern
- **WHEN** they look for the prompt
- **THEN** none is offered until they surface

### Requirement: The anchor ends at dusk
At dusk (18:00) the host SHALL weigh the anchor: the crew climbs aboard, the boat resumes its lap where it stopped, and every player on the island reads «La tripulación subió a la lancha y levó el ancla. Se acabó el chapuzón.», or «Rodríguez cuenta los chalecos... y le falta uno.» when the boat was robbed. Nothing else follows from the theft. Solo: the same.

#### Scenario: Solo, dusk after a theft
- **GIVEN** one offline player who robbed the anchored boat unseen
- **WHEN** the clock reaches 18:00
- **THEN** the crew is gone from the water, the boat is on its lap and the player reads «Rodríguez cuenta los chalecos... y le falta uno.»
