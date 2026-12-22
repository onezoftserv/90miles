## ADDED Requirements

### Requirement: What to dodge is heard coming
On the crossing its player rides, each peer SHALL hear a waterspout from its call until it passes, and a rock that the vessel runs into if nobody paddles from the moment it is on the sea: each a loop that grows as it comes, from the side it bears down on. The rock's SHALL stop as soon as the vessel is clear of it and return if it is not. Floating sticks SHALL have no warning sound.

#### Scenario: Solo, a rock ahead
- **GIVEN** one offline player on a raft with a rock on its course four seconds away
- **WHEN** they paddle clear of it
- **THEN** the water breaking on it was heard from its side, and stops as they clear it

#### Scenario: A rock that misses
- **WHEN** a rock comes down a lane the vessel is not in
- **THEN** nothing is heard of it

### Requirement: Fins, mats and the current are heard
Each peer SHALL hear, once each and from where it is: a fin as it comes up (the tiger's with her own sting), its lunge just before the pass lands, or its leaving when a rider shooed it; the lookout's whistle for each thing they call early; a mat of sargassum that catches the vessel; and the current as it starts to push the vessel past its warning.

#### Scenario: Solo, shooed
- **GIVEN** one offline player and a fin beside their raft
- **WHEN** they shoo it before it strikes
- **THEN** it was heard coming up and leaving, and no lunge

### Requirement: Whoever comes by is heard
An encounter SHALL be heard once as it comes onto the sea, from where it is, when a rider takes it, and as it is left behind, with the sounds its data names; a mood of the run can name another first sound. An empty one is silent.

#### Scenario: Solo, the balseros you robbed
- **GIVEN** one offline player in a run that robbed the other balseros
- **WHEN** their raft comes into sight
- **THEN** oars are heard, and no greeting

### Requirement: The stern line is heard
On the crossing its player rides, each peer SHALL hear the line thrown, its run as a loop while a fish runs with it, creaks that come faster as its tension rises while somebody reels, and a fish that got away. What a rider held SHALL be heard falling in after their own splash, and sinking.

#### Scenario: Solo, held too long
- **GIVEN** one offline player reeling a fish through its run
- **WHEN** the tension rises until the line parts
- **THEN** the creaks came closer and closer together before it did

### Requirement: The night, the fog and the last lights
- On a crossing by night, out of a squall, the `sea_laps` loop SHALL play.
- In a weather the bank lists as fog, the sea and the day birds SHALL be softer, and `fog_horn` SHALL be heard now and then from any side, at gaps the audio picks and the game never reads.
- From the moment the last crossing's true lights show, `florida_lejos` SHALL rise until the crossing ends. While the false ones show, `neon_buzz` SHALL be heard from their side by a player who believes them, and by nobody else.
- The coast guard cutter SHALL be heard with the engine and the siren its tuning names.

#### Scenario: Solo, the last crossing
- **GIVEN** one offline player with little hope left on the last crossing
- **WHEN** the lights come up
- **THEN** Florida is heard, and no neon

### Requirement: Hearing what the sea brings never changes the simulation
The signs of this change SHALL write nothing to the session, its bodies or its crossings, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Reading only, alone
- **GIVEN** the same crossing run twice for one offline player, once with the signs listening
- **WHEN** both end
- **THEN** their states are equal
