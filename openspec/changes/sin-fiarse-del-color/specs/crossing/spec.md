## MODIFIED Requirements

### Requirement: Vigía
A rider SHALL be able to stand watch at the bow. Each deck has a bow spot: the middle of its north edge, a quarter tile in; on a board route each rider's is the nose of their own board. A rider counts as on watch while they are aboard and untied, alive, not downed, connected, not paddling, and within 0.5 tile of their bow spot (`vigia_reach_tiles`). A rider who has counted for 2 s without a break (`vigia_stand_s`) is the lookout, and stays the lookout until they stop counting; with the watch free it goes to the first such rider in rider order. There is at most one lookout, and it serves the whole party. No button is held, and no rider starts a crossing within reach of a bow spot. The host decides who the lookout is; every peer holds the host's answer. The bow spot is marked on the deck; the mark is hollow while nobody keeps the watch, and whole and lit while there is a lookout. Every number is in `crossing_tuning.tres`.

With exactly 1 player the one rider can be the lookout. They can still plug a leak or shoo a fin within reach of the bow; they cannot paddle or tie down and keep the watch.

#### Scenario: Taking the watch
- **GIVEN** a raft crossing and a rider who walks to the bow spot
- **WHEN** they have stood there 2 s
- **THEN** they are the lookout on the host and on every client

#### Scenario: Nobody at the bow
- **GIVEN** a raft crossing whose riders stay at their starting spots or at the paddles
- **WHEN** the crossing runs
- **THEN** there is no lookout and every beat is warned at its usual time

#### Scenario: A tied rider keeps no watch
- **GIVEN** a lookout
- **WHEN** they tie down
- **THEN** there is no lookout

#### Scenario: A crew splits the jobs
- **GIVEN** two riders on a raft, one at the bow spot for 2 s
- **WHEN** the other holds a paddle
- **THEN** the first is still the lookout and the raft slides

#### Scenario: Solo cannot watch and paddle
- **GIVEN** a 1-player raft crossing with the rider the lookout
- **WHEN** they go to a paddle and hold it for 1 s
- **THEN** the raft slides and there is no lookout
