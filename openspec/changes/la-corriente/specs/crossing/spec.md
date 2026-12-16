## MODIFIED Requirements

### Requirement: Steering and current
The Gulf Stream SHALL push the vessel east at 1 tile/s on mid and far crossings (the crossings that leave an island of the mid or far distance band: islands 3, 4 and 5 of the shipped journey; "The Gulf Stream on mid and far crossings"). Any player aboard steers against it with no held station, cutting drift to 0.25 tile/s; a Maestro, a player with Navigation ≥ 2 or anyone with compass+charts aboard cancels drift. With nobody aboard, drift stays 1 tile/s. Drift is a lateral offset capped at 40 tiles and never lengthens the crossing; a crossing whose offset reached the cap is carried past the island as "Riding a current" says: every living rider loses 30 energy, the riders land on the next island the party chose, and the vessel is never beached (changes docs/GAME_DESIGN.md §8, which said it skips to a harder chain). The broken compass and the map without north (secret-cay) never count as the compass or the charts. Paddling (crossing "Paddling") moves the vessel within the sea to dodge and reach things; it never adds to, cuts or cancels the drift offset. (Changes docs/GAME_DESIGN.md §8.) Every case holds with exactly 1 player: a lone rider aboard steers, and alone in the water is carried at the whole push.

#### Scenario: No one steers
- GIVEN a mid crossing with no Maestro and no compass+charts aboard
- WHEN the Gulf Stream pushes the vessel 20 tiles east
- THEN the drift offset is 20 tiles and the crossing's length is unchanged

#### Scenario: Solo player steers weakly
- GIVEN a 1-player run whose only player is a Pescador with Navigation 0 and no compass or charts, aboard a raft on a 120 s far crossing
- WHEN the crossing runs to its end, including a squall during which the player ties down
- THEN drift was 0.25 tile/s throughout, the offset ends at 30 tiles, the crossing lasted 120 s and the party arrives at the chosen island

#### Scenario: Solo Maestro cancels drift
- GIVEN a 1-player run whose only player is a Maestro aboard a raft on a 90 s mid crossing
- WHEN the crossing ends
- THEN the drift offset is 0 tiles

#### Scenario: Offset reaches the cap
- GIVEN a 1-player run on a 120 s far crossing whose player, at energy 100, falls in at 20 s and climbs back aboard at 40 s, with nobody aboard in between
- WHEN the crossing runs to its end
- THEN the offset is 25 tiles at 40 s, reaches 40 tiles at 100 s and grows no further, the crossing still ends at 120 s, the player lands on the chosen island with 30 less energy, and the raft is not beached there

#### Scenario: The broken compass and the map do not cancel drift
- GIVEN a 1-player run whose only player is a Pescador with Navigation 0 carrying the broken compass and the map without north, aboard a raft on a 120 s far crossing
- WHEN the crossing runs to its end with the player aboard
- THEN drift was 0.25 tile/s throughout, as with no compass or charts

#### Scenario: Paddling is not drift
- **GIVEN** a 1-player run whose only player paddles a raft 6 tiles east of the line and holds it there for 20 s on a 120 s far crossing
- **WHEN** the crossing runs to its end
- **THEN** the drift offset is the same as if they had never paddled

### Requirement: Coast drift
On coast crossings (the crossings that leave an island of the coast band: a drawn island, which the sandbar and the coast cay, islands 1 and 2, and the secret cay are), the crossing SHALL record a drift offset of 0 tiles for every route with no current of its own (`current_tiles_per_s` 0: the raft, the swim, the carriers): the Gulf Stream rule of Steering and current applies only to mid and far crossings, and paddling never adds to the drift. A route that rides a current drifts by "Riding a current" on any band. The same holds with exactly 1 player.

#### Scenario: Solo coast raft has no drift
- GIVEN a 1-player raft crossing from the sandbar
- WHEN it ends
- THEN its result records a drift offset of 0 tiles

#### Scenario: Solo paddles and still records no drift
- **GIVEN** a 1-player raft crossing from the sandbar whose player paddled to 6 tiles east of the line and stayed there to the end
- **WHEN** it ends
- **THEN** its result records a drift offset of 0 tiles

## ADDED Requirements

### Requirement: The Gulf Stream on mid and far crossings
On a crossing that leaves an island of the mid or far distance band (its chain's band, data: on the shipped journey islands 3 and 4 are mid and island 5 mid or far; a drawn island is the coast), every peer SHALL give a vessel with less current of its own the Gulf Stream's current (data, 1 tile/s), from what it already knows (the session's island keeper), once the crossing's plan is known, with nothing more sent. The built drift's rules SHALL apply: riders aboard cut it, a navigator cancels it, the vessel's own drift factor scales it, and the overshoot costs energy on landing and the vessel. Swimmers' routes and routes with as much current of their own or more SHALL keep their own. The final crossing keeps the Strait's current ("The Gulf Stream on the final crossing"). A crossing given the Stream SHALL open with a line naming it, for a time of its own (data). Solo: the same with one rider, who steers it alone; with nobody aboard there is nobody to cut it.

#### Scenario: Solo, a raft in the Stream
- **GIVEN** one offline player aboard a raft leaving island 3
- **WHEN** 10 s pass
- **THEN** the raft has drifted 2.5 tiles east, the HUD opens with the Stream's line and shows the drift gauge

#### Scenario: Nobody aboard
- **GIVEN** a raft leaving island 5 whose only rider is in the water
- **WHEN** 10 s pass
- **THEN** the raft has drifted 10 tiles east

#### Scenario: Solo, carried past the island
- **GIVEN** one offline player at energy 100 aboard a raft leaving island 3, who swims beside it for the first 40 s and then climbs back aboard
- **WHEN** the crossing ends and the party lands
- **THEN** the offset reached 40 tiles, the player lands on the island they chose with 30 less energy, and no raft is beached there

#### Scenario: The coast and the cay off the journey
- **GIVEN** a raft leaving island 2, and another leaving the secret cay found from island 4
- **WHEN** either crossing ends
- **THEN** each records a drift offset of 0 tiles and neither opens with the Stream's line

#### Scenario: A route with its own current
- **GIVEN** the Gulf Stream route (2 tiles/s of its own) leaving island 4
- **WHEN** the crossing begins
- **THEN** it keeps its own current and the HUD does not open with the Stream's line

#### Scenario: Both peers drift alike
- **GIVEN** a host and a client aboard a raft leaving island 3
- **WHEN** the crossing runs
- **THEN** both peers' vessels ride the Stream, the client's offset follows the host's, and both open with the Stream's line
