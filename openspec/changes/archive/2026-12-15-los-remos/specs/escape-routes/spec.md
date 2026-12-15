## ADDED Requirements

### Requirement: The rowboat
Route `bote_remos` SHALL be the lighthouse keeper's rowboat, tied at the dock: a sighting carrier on the shore water nearest the dock's cell, showing at any hour and found within 10 tiles. The lighthouse key SHALL offer it on every run, standard or dark variant, beside the raft, and still roll one or two of the Gulf Stream, the fishing boat, the dolphins and the sail (`docs/ISLANDS.md` "Lighthouse key", escape routes). With exactly 1 player nothing differs.

#### Scenario: Every lighthouse offers the rowboat by its dock
- **GIVEN** island 4 of `lighthouse_caridad` generated for a 1-player run, for each of 200 run seeds
- **WHEN** its routes are rolled
- **THEN** it offers the raft and the rowboat and one or two of the other four, and the rowboat starts at the dock's cell

#### Scenario: The dark lighthouse keeps its rowboat
- **GIVEN** a lighthouse island whose variant is `apagado`
- **WHEN** it is furnished
- **THEN** the rowboat floats on the water beside the dock as on the standard island

### Requirement: Mending the rowboat
The rowboat SHALL be bailed with an 8 s hold, then take two oars, one a use, each a hardwood or a shovel oar from the user's own hands, in a 12 s hold. An island offering it SHALL lay 2 hardwood as one stack (route finds). Its care is a repair: a companion near it who mends faster shortens both holds. The host keeps the care; every peer and joiner sees it. With exactly 1 player, offline, the lone player bails it and shapes both oars.

#### Scenario: Solo rows away from the lighthouse
- **GIVEN** a 1-player run, offline, landed on island 4 `lighthouse_caridad` with nobody else in the party
- **WHEN** the player picks up the laid hardwood, bails the rowboat, gives it the two pieces and launches
- **THEN** the bailing held 8 s and each oar 12 s, the crossing starts on a boat of integrity 120, and the player lands on island 5

#### Scenario: Papo shapes the oars twice as fast
- **GIVEN** a bailed rowboat and Papo, alive and following, within his skill range of it
- **WHEN** a player with a hardwood in hand reads the oar's hold
- **THEN** it is 6 s, and the bailing of another rowboat beside Papo is 4 s

#### Scenario: A ready oar counts
- **GIVEN** a bailed rowboat and a player carrying one shovel oar and one hardwood
- **WHEN** the player gives it two oars
- **THEN** the hardwood goes in first, then the shovel oar, and the rowboat takes riders

#### Scenario: With no oars it carries nobody
- **GIVEN** a bailed rowboat holding one oar
- **WHEN** a player asks to start the route
- **THEN** it is refused, and the prompt still asks for an oar (1/2)

#### Scenario: A client mends it through the host
- **GIVEN** a host and a client on the lighthouse key
- **WHEN** the client's player bails the rowboat and gives it two hardwood
- **THEN** the client sees each step, the host keeps the care, and a client that joins afterwards finds it bailed with both oars

### Requirement: The rowboat's crossing
Mended, the rowboat SHALL take everyone within 5 tiles: a boat of integrity 120, not beached, 75–90 s, threats ×1, sharks and squall damage ×0.75, nobody thrown off. Once its riders leave it is gone for every peer. A party that leaves in it leaves its raft behind. With exactly 1 player, offline, the lone rider is everyone and lands as on any crossing.

#### Scenario: The boat is gone once it leaves
- **GIVEN** a host and a client on the lighthouse key, the rowboat mended
- **WHEN** the party launches it
- **THEN** the crossing is a boat of integrity 120, and on the next island no rowboat or raft from the lighthouse is kept

### Requirement: Care step holds
A care step SHALL take each unit in its own hold when it names one (`hold_s` above 0), and in the carrier's usual 1 s hold otherwise. On a carrier whose care is a repair, a companion near it whose skill mends faster SHALL divide that hold by the skill's factor, as it divides the bailing. The rest of the care is unchanged. With exactly 1 player nothing differs.

#### Scenario: The wreck's steps keep their short hold
- **GIVEN** the wreck bailed and waiting for its nails, whose step names no hold
- **WHEN** a player reads the hold
- **THEN** it is 1 s, with or without Papo beside it
