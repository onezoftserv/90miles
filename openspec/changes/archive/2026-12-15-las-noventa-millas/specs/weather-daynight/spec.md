## ADDED Requirements

### Requirement: The last tide
On an island whose chain's land is submerged at high tide (`ChainData.submerged_at_high_tide`), the island's tide keeper SHALL flood the land instead of turning the day's tide: the island has no tide band and no chamber; each land cell's ring is its Chebyshev distance to the nearest water of the built terrain; at the steps `TideTuning.flood_at` lists, as fractions of the chain's `time_limit_s` counted from the island's furnishing on the host's own clock (which stops while the tree is paused), step k of n turns every land cell of ring k or less into shallows on the live ground, and the last step turns every land cell. The built layout's terrain never changes. The host sends each step to every client and to a joiner with its join state, and every peer applies it to its own live ground, so bodies, the terrain art and the creatures' grids follow. On the host a lit fire on a flooded cell goes out. Pick-ups stay where they lie. A player on a flooded cell swims. With exactly 1 player offline the steps come by the same clock and nothing is sent.

#### Scenario: The bar floods ring by ring
- **GIVEN** a final bar, 1 player offline, the shipped steps (0.5, 0.75, 1.0) of 360 s
- **WHEN** 179 s, then 181 s, then 271 s, then 361 s have passed since the island was furnished
- **THEN** no sand is under water at 179 s; at 181 s every ring 1 cell is shallows and every other sand cell is beach; at 271 s rings 1 and 2 are shallows; at 361 s no beach is left on the live ground, and the built terrain still has all its sand

#### Scenario: A paused tree holds the tide
- **GIVEN** a solo player on a final bar, 100 s after landing
- **WHEN** the run menu pauses the tree for 300 s of wall time
- **THEN** the tide's clock still reads 100 s and no ring has flooded

#### Scenario: A fire goes out under the tide
- **GIVEN** a lit fire on a ring 1 cell of a final bar, on the host
- **WHEN** the first step floods ring 1
- **THEN** the fire is out

#### Scenario: A client reads the host's flood
- **GIVEN** a host and a client on a final bar
- **WHEN** the host's tide reaches its second step
- **THEN** the client's live ground has rings 1 and 2 under water and the same cells as the host's

#### Scenario: Other islands keep the day's tide
- **GIVEN** a reef island and a rocky key
- **WHEN** their tide keepers are made
- **THEN** each has its tide band and turns with the day clock, and neither floods
