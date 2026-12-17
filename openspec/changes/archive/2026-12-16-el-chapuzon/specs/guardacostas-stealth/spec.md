## ADDED Requirements

### Requirement: A boat at anchor
A patrol boat SHALL have an `ANCHORED` state (appended to its states), in sight and not an alert. Anchored, the boat holds its place and facing, its loop clock does not run, it starts no sweep and it keeps no water watch; its light follows its phases as ever. Smoke, noise, a seen launch and its crew's alarm SHALL first weigh the anchor (the boat back on its lap at its stopped clock, its crew aboard at once) and then be answered exactly as on the lap. A squall sends it to port as from any state. When the anchor is weighed with no alert, the boat resumes its lap where it stopped. The danger music reads an anchored boat as one on its lap; its motor's swell is silent. Solo: the same.

#### Scenario: The clock stands still
- **GIVEN** a boat anchored at lap time 40 s
- **WHEN** 60 s pass with nothing waking it
- **THEN** it has not moved and, weighed at dusk, it resumes its lap at lap time 40 s

#### Scenario: A launch wakes it
- **GIVEN** an anchored boat and a player who launches a raft from its island by day
- **WHEN** the launch is seen
- **THEN** the boat is no longer anchored and answers the launch as a boat on its lap does

#### Scenario: No water watch
- **GIVEN** an anchored boat and a swimmer in deep water 3 tiles from it, more than 3.5 tiles from every swimmer of its crew
- **WHEN** a step passes
- **THEN** the boat does not spot them

### Requirement: The crew in the water sees
While the boat is anchored, its crew (its squad's size) SHALL swim in circles round it as the host laid them (island-generation "The patrol that stops"). Every step, the host SHALL treat as seen every living player on the island who is not a captive, not hidden (not crouched in cover, not under water) and within 3.5 tiles of a swimmer. The first player seen ends the anchor (the crew aboard at once) and is spotted by the boat with cause `crew`, answered as any spot: a swimmer in deep water is chased and hauled, a player ashore brings the squad or the lock. Every player on the island reads the swimmer's shout «¡Capitán, hay un individuo en el agua!». The crew sees nothing more once the anchor is over. Solo: the one player can be seen the same way.

#### Scenario: Solo, seen at the stern
- **GIVEN** one offline player swimming at the surface 1 tile from a swimmer of the anchored boat
- **WHEN** a step passes
- **THEN** the anchor is over, the boat chases them and they read the shout

#### Scenario: Under water, unseen
- **GIVEN** a player diving 1 tile from a swimmer
- **WHEN** a step passes
- **THEN** they are not seen and the boat stays anchored

#### Scenario: Hidden ashore
- **GIVEN** a player crouched in cover on the beach 2 tiles from a swimmer
- **WHEN** a step passes
- **THEN** they are not seen
