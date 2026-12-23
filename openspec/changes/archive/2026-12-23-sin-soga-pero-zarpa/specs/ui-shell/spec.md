## MODIFIED Requirements

### Requirement: Objective at launch and at sea
While the local player has left the island on a crossing, the objective row SHALL read "Aguanta hasta tierra" ("Hold on till land"). Otherwise, while the island's built raft stands under the line its launch is warned at (50), it reads "Remienda la balsa: 18/100" ("Mend the raft: 18/100") with the raft's integrity and maximum, by day and by night. One at 30 or more, which may leave, is told so only where it can be mended: on an island that keeps a rope only for a raft too worn to leave (`ChainData.loose_raft_kit`, the last bar), and while neither the player nor a mate standing there carries a rope, or the cloth that braids one (or that a mechanic caulks with), the row goes on to the lines after it. Otherwise, while the island's raft is built and the launch would not wait for the dark ("Objective waits for the dark"), it reads the island's launch line (content-data "Launch lines"), or the default "Zarpa pa'l norte" ("Set off north"). With exactly 1 player, offline, the lines are the same.

#### Scenario: Built, then at sea
- **GIVEN** a solo player, offline, on the sandbar at night with the raft built
- **WHEN** the HUD is drawn, and again after they launch
- **THEN** the row reads "Zarpa pa'l cayo", then "Aguanta hasta tierra" for the whole crossing

#### Scenario: The coast cay uses the default line
- **GIVEN** a solo player, offline, who reached the coast cay with an intact raft, at night
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Zarpa pa'l norte"

#### Scenario: Solo lands with a broken raft
- **GIVEN** a solo player, offline, on an island by day whose beached raft is at 18 of 100
- **WHEN** the HUD is drawn, and again with the raft mended to 53
- **THEN** the row reads "Remienda la balsa: 18/100", then "Espera la noche pa' zarpar" while a patrol boat would see the launch

#### Scenario: The last bar has no rope for a raft that may leave
- **GIVEN** a solo player, offline, on the last bar at night with an empty bag and a raft at 40 of 100
- **WHEN** the HUD is drawn, and again with a rope in the bag
- **THEN** the row reads the launch line, then "Remienda la balsa: 40/100"
