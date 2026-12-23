## MODIFIED Requirements

### Requirement: Lashing wear on arrival
Every arrival SHALL loosen the beached raft: the raft that "Beaching by vessel" puts on the next island's site has the integrity its crossing left, less 30, less 5 more for each ramp stage of the island it left (`Journey.stage`: 30 from the sandbar and the coast cay, then 35, 40, 45), each less a tenth for every Experiencia level of the run (endings-progression "Experiencia levels"), never below 0. A raft worn to 0 is lost: no raft is beached, and the site holds what was left of it ("Salvage from a raft lost to the landing", los-restos). Its maximum and its fittings are unchanged. The numbers are in `crossing_tuning.tres`. A capture's restart or release beaches nothing and salvages nothing, as before. With exactly 1 player the same holds.

#### Scenario: Solo arrives on the coast cay
- **GIVEN** a 1-player run whose raft crossing from the sandbar ends with the raft at 70 of 100, with a toldo
- **WHEN** the player arrives on the coast cay
- **THEN** the beached raft is at 40 of 100 and still has its toldo

#### Scenario: Wear by stage
- **GIVEN** a raft that ends its crossing from island 4 (stage 2) at 48
- **WHEN** the party arrives
- **THEN** the beached raft is at 8

#### Scenario: Worn through
- **GIVEN** a 1-player run whose raft set out at 80 of 100 and ends its crossing from island 5 (stage 3) at 45
- **WHEN** the player arrives on island 6
- **THEN** no raft is beached and the raft site holds 2 inner tubes, 3 driftwood and 1 rope

#### Scenario: Solo at the top Experiencia level
- **GIVEN** a 1-player run at Experiencia level 8 whose raft set out at 80 of 100 and ends its crossing from island 5 (stage 3) at 45
- **WHEN** the player arrives on island 6
- **THEN** the beached raft is at 36, where at level 0 it would be lost
