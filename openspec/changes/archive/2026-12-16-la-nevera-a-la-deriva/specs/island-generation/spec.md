## ADDED Requirements

### Requirement: The floating cooler
On a generated island whose chain is in the mid or far band (`docs/ISLANDS.md` "Set pieces", row 1, "Any", read as any generated island before the final approach: the drawn sandbar and coast cay have no chain, and the last bar floods), the floating cooler's set piece (`floating_cooler`) SHALL stand when its roll holds for that island: `chance` 0.2 on dice of its own (the run seed, the island's number in the run and the piece's id), never at run seed 0, so every peer knows it with no message and no other roll of the island moves. Once a player has taken the cooler in a run (the run flag `set_piece:floating_cooler:agarrar`), it stands on no later island of that run. It never stands on an off-graph island.

Where it stands, a sealed cooler SHALL float on a deep-water cell exactly 6 tiles (Chebyshev) from the nearest land of the built island, chosen on the piece's own dice among every such cell; with no such cell, the cells at the first of 7, 5 and 8 tiles that has one; with none of those, the piece does not stand. The set piece's two reef sharks SHALL be in the water round it: spawned by the host in deep water within 3 tiles of it, keeping round it (creatures-ai "A home range given by a set piece"), and staying after the cooler is gone. They are not scaled by party size. The first time a player on the island comes within 10 tiles of the cooler while it floats, that player reads «Allá afuera flota una nevera cerrada... y hay aletas dándole la vuelta.» once in the stay.

A player who is swimming and can act (alive, on their feet, nobody's captive) MAY hold interact 1 s on the floating cooler ("Agarrar la nevera") from within interact reach (1 tile); the hold's end counts while they are still within 1.5 tiles of it, as a swimmer drifts. The first hold held to its end SHALL take it on the host: the player gets one closed cooler (`nevera_cerrada`, crafting-inventory "The cooler") in one strip slot, sealed with the set piece's contents (2 cans of carne rusa, 2 salted fish, 1 compota and 1 can of beer); the run flag `set_piece:floating_cooler:agarrar` is set; the cooler is gone from the water. With no free slot, or with the cooler and what it holds over the player's carry limit, nothing is taken: the player reads «No tienes dónde cargar la nevera.» and it keeps floating. A player who is not swimming (standing on land or on a reef flat, or floating spent with no energy left) is not offered it. Nothing of the island's rows, POIs, pick-ups or other creatures moves because the piece stands. Solo: the one offline player meets it, swims out and takes it alone, with the same two sharks and the same contents.

#### Scenario: Solo, the grab
- **GIVEN** one offline player on island 3, the floating cooler's roll holding there, with free strip slots
- **WHEN** the player swims to within 1 tile of the cooler and holds interact 1 s
- **THEN** a closed cooler holding 2 cans of carne rusa, 2 salted fish, 1 compota and 1 can of beer is in their strip, the run flag `set_piece:floating_cooler:agarrar` is set and the cooler no longer floats

#### Scenario: Not from the shore
- **GIVEN** the same player standing on dry ground (land or a reef flat) 1 tile from the cooler's cell
- **WHEN** the prompt is read
- **THEN** the grab is not offered

#### Scenario: No room
- **GIVEN** a swimming player beside the cooler with every strip slot full
- **WHEN** they hold interact 1 s on it
- **THEN** nothing is taken, they read «No tienes dónde cargar la nevera.» and the cooler still floats

#### Scenario: Its place
- **GIVEN** 30 run seeds of each mid and far chain (the reef, the mangrove, the rocky key, the lighthouse key, the storm key and the shipwreck reef)
- **WHEN** each island is built and the cooler's cell is read twice
- **THEN** a cell is found on every island, it is the same cell both times, it is deep water 5 to 8 tiles from land, and it is 6 tiles out on at least 95% of each chain's islands

#### Scenario: One stay in five
- **GIVEN** 2,000 run seeds and island 4
- **WHEN** the piece's roll is read for each
- **THEN** it holds for 18 to 22% of them, and never at run seed 0

#### Scenario: Only before the final approach
- **GIVEN** the piece pinned to stand
- **WHEN** island 2 (the coast cay), a reef at island 3 and the last bar at island 6 are furnished
- **THEN** only the reef has a floating cooler

#### Scenario: Once taken, gone for the run
- **GIVEN** a run in which a player took the cooler on island 3
- **WHEN** island 4 is furnished with the piece's roll holding there
- **THEN** no cooler floats on it

#### Scenario: The sharks round it
- **GIVEN** an island where the cooler floats, its creatures placed
- **WHEN** the island's creatures are read
- **THEN** two reef sharks more than the island's own are in deep water within 3 tiles of the cooler, each keeping within 4 tiles of it while it patrols

#### Scenario: The first sight
- **GIVEN** one offline player on an island where the cooler floats, more than 10 tiles from it
- **WHEN** they walk to within 10 tiles of it, away again and back
- **THEN** they read the line once

#### Scenario: Nothing else moves
- **GIVEN** one run seed with the piece pinned to stand and pinned not to stand on island 3
- **WHEN** the island is built and furnished
- **THEN** its rows, POIs, pick-ups and the creatures of its own spawn rules are the same
