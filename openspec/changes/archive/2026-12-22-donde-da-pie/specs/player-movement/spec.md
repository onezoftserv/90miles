## MODIFIED Requirements

### Requirement: Swimming
The player SHALL swim in shallow and deep water at 3 tiles/s, draining 3 energy/s. At energy 0 the player can only float: in deep or brackish water they drift with the current; in the shallows they stand on the bottom, no current carries them, and they wade the way they hold at the crawl's 1 tile/s. On an island a player who runs out of energy where they cannot stand SHALL be winded: they float with their strokes ignored until they have their breath back ("A float keeps its breather"), then swim again; reaching land or the shallows ends it at once. A rider on a crossing is never winded (the crossing runs its own swim). Diving (hold crouch in water) hides the player from searchlights for 5 s and costs 10 energy.

#### Scenario: Exhausted swimmer
- GIVEN a player swimming with energy 3
- WHEN 1 s passes
- THEN the player is floating, speed 0, and drifts 1 tile/s in the current direction

#### Scenario: Solo, holding the arrows while winded
- GIVEN one offline player in deep water with energy 0, holding a move direction
- WHEN 1 s passes
- THEN they float and only the current moves them
- AND about 22 s later they have 25 energy and swim the way they hold

#### Scenario: Solo, spent at the water's edge
- GIVEN one offline player standing in the shallows, holding interact on the raft they are building, with energy 0
- WHEN 10 s pass
- THEN they are where they were
- AND holding a direction moves them 1 tile/s
