## MODIFIED Requirements

### Requirement: The crew in the water sees
While the boat is anchored, its crew (its squad's size) SHALL swim in circles round it as the host laid them (island-generation "The patrol that stops"). Every step, the host SHALL treat as seen every living player on the island who is not a captive, not hidden (not crouched in cover, not under water) and within 3.5 tiles of a swimmer. The first player seen ends the anchor (the crew aboard at once) and is spotted by the boat with cause `crew`, answered as any spot: a swimmer in deep water is chased and hauled, a player ashore brings the squad or the lock. Every player on the island reads the swimmer's shout «¡Capitán, hay un elemento en la zona!», which holds for whoever was seen, in the water or on the beach. The crew sees nothing more once the anchor is over. Solo: the one player can be seen the same way.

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

## ADDED Requirements

### Requirement: The jet-ski says what it heard
When a noise brings the jet-ski patrol, its crew SHALL call out about the noise, unless one was called a moment ago ("The same cause is called once"), in at least three ways ("The loudhailer in other words"), and never that they saw somebody or that somebody is to come out of the water: they have seen nobody yet. The same with exactly 1 player, offline.

#### Scenario: Solo, chopping by the shore
- **GIVEN** exactly 1 player, offline, making noise ashore by day with the jet-ski in earshot
- **WHEN** it turns towards them
- **THEN** the crew asks who is making that racket
