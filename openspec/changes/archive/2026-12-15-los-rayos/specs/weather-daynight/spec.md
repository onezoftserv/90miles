## ADDED Requirements

### Requirement: Lightning comes with the storm key's storms
Lightning SHALL be a weather hazard (`rayos`) that comes with the storms its data lists (the hurricane and the squall), only on islands of the chain families it lists (the storm key). From 30 s before such a storm comes in until it passes, the host strikes once every 9 to 15 s (12 s, a quarter either way), on dice of its own seeded by the run seed and the island, so the same run strikes at the same seconds. No other island ever gets it. With exactly 1 player, offline, the same rule holds.

#### Scenario: The hurricane brings lightning
- **GIVEN** one offline player landing on the storm key
- **WHEN** the hurricane is warned and comes in 150 s later
- **THEN** no strike falls in the first 120 s of the warning, the first strike is marked between 9 and 15 s after the strikes begin, and strikes keep falling 9 to 15 s apart until the hurricane passes, then stop

#### Scenario: A squall elsewhere is only a squall
- **GIVEN** a squall that comes in on a reef island
- **WHEN** it runs its course
- **THEN** no strike is marked or falls

#### Scenario: Same run, same strikes
- **GIVEN** two runs on the same seed and a third on another, each on the storm key with one player sheltered
- **WHEN** each hurricane runs its course
- **THEN** the first two strike at the same seconds and the third at others

### Requirement: A strike seeks the tallest point near a player out in the storm
Each strike SHALL pick, by the host's dice, one exposed player: on the island, on their feet, under no roof and in no dry pit, not crouched and not diving. If a standing POI that draws lightning (the casuarina grove) stands within 3 tiles of them, the bolt goes to that POI; otherwise it goes to where the player stands. With nobody exposed, the bolt goes to such a POI if the island has one, else to open land at least 6 tiles from every player.

#### Scenario: The player is the tallest point
- **GIVEN** one offline player standing on open sand during the hurricane, 10 tiles from the grove
- **WHEN** a strike is marked
- **THEN** it is marked where the player stands

#### Scenario: The grove draws the bolt
- **GIVEN** one offline player standing 2 tiles from the casuarina grove during the hurricane
- **WHEN** a strike is marked
- **THEN** it is marked on the grove, not on the player

#### Scenario: Nobody out
- **GIVEN** every player in the family's house during the hurricane
- **WHEN** a strike is marked
- **THEN** it is marked on the grove, and no player loses health when it falls

#### Scenario: A crouched player is not picked
- **GIVEN** two players out in the hurricane, one crouched and one standing
- **WHEN** a strike is marked
- **THEN** it is marked where the standing player is

### Requirement: A strike is marked before it falls
Every strike SHALL be marked on the ground at its spot, on every peer, for the hazard's tell (1.5 s) before the bolt falls there. The bolt falls on the marked spot whoever has moved since. A player who steps more than a tile away, crouches or reaches shelter in that time is not struck.

#### Scenario: Stepping away
- **GIVEN** one offline player out in the hurricane, with a strike marked at their feet
- **WHEN** they walk 2 tiles away before the tell ends
- **THEN** the bolt falls on the marked spot and they keep their health

#### Scenario: The mark is the warning
- **GIVEN** a strike marked during the hurricane
- **WHEN** 1.4 s pass
- **THEN** the bolt has not fallen, and it falls by 1.5 s

### Requirement: Stay low
When a bolt falls, every exposed player standing within a tile of its spot SHALL be struck (survival-meters "The lightning's harm"). A player who is crouched or diving, or who is sheltered, SHALL NOT be struck, however close. A downed player is never struck.

#### Scenario: Crouching under the mark
- **GIVEN** one offline player with a strike marked at their feet
- **WHEN** they crouch before the tell ends and stay crouched while it falls
- **THEN** they keep their health

#### Scenario: Standing under the mark
- **GIVEN** one offline player with 100 health and a strike marked at their feet
- **WHEN** they stand still until it falls
- **THEN** they have 80 health and the cause of the loss is `lightning`

#### Scenario: Under the trees
- **GIVEN** one offline player standing beside the casuarina grove when a strike marked on the grove falls
- **WHEN** the bolt falls
- **THEN** they lose 20 health

### Requirement: Lightning on every peer
The host SHALL decide every strike and tell every client when it is marked and when it falls, so each peer marks and draws the same spot at the same moment. A client's crouch counts as the host reads it from the client's movement. A peer that joins mid-storm sees the strikes from then on and none from before. With exactly 1 player, offline, nothing is sent.

#### Scenario: A client sees the host's strike
- **GIVEN** a host and a client on the storm key during the hurricane, the client's player out on the sand
- **WHEN** a strike is marked at the client's player and falls
- **THEN** the client marks and draws it at the same spot, and the client's player loses 20 health on both peers

#### Scenario: A crouched client
- **GIVEN** the same, with the client's player crouched when the bolt falls
- **WHEN** the bolt falls
- **THEN** the client's player keeps their health on both peers

### Requirement: A strike that falls close is said once
The first bolt that falls within 6 tiles of a player on an island SHALL make that player say, once on that island, a line that teaches the counter ("¡Ñó, cayó cerquita! Pa'l piso, pa'l piso." / "Ñó, that one landed close! Get down, get down."), over their head on their own peer only, or on the notice row when they cannot speak.

#### Scenario: Once on the island
- **GIVEN** one offline player out in the hurricane
- **WHEN** three bolts fall within 6 tiles of them
- **THEN** they say the line once
