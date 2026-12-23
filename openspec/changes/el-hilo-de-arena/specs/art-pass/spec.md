## ADDED Requirements

### Requirement: Ground one tile wide is a strip
Where a cell's neighbour across a side counts for the cell's layer while neither corner of that side does (Land edges), the two SHALL still be drawn joined: the cell takes a thin piece, the tile of its own corners with an arm to each such neighbour, about half a tile wide, whose edge meets the neighbour's on the same pixels, and whose two banks never swell or draw in at the same place. The sand SHALL have a thin piece for each of the 31 ways a mask and such sides go together, and the foam a row for each, along the strip's sides and never across the way it goes on, and in every frame at least a quarter of the tile SHALL stay dry between the two banks. The rock, the shingle, the cliff, the hammock, the mangrove's mud and the buoy's deck SHALL have them too, cut to the sand under the cell so that no pixel of a ground hangs over the water, with the rim, the lip and the face over the water that their other tiles have. On whole sand such a ground SHALL end in a short nose that draws in, but for the deck. A cell with no such neighbour SHALL keep the tile it had, so a lone cell is still an islet; the scrub SHALL have no thin pieces, so a row of single bushes stays a row of bushes. A tide pool SHALL stand by itself: no arm leaves its cell and none reaches it. Drawing only: the grid, the steps, the tides and every roll are unchanged, and with exactly 1 player nothing differs.

#### Scenario: A strip that turns and forks
- **GIVEN** a strip of beach one tile wide in the shallows, with a bend, a fork and two ends
- **WHEN** its sand and its foam are picked
- **THEN** every cell of it takes a thin piece with an arm to each neighbour of the strip, and its foam that piece's row

#### Scenario: Any two land cells side by side touch
- **GIVEN** two land cells side by side, and the ten cells round them land or water in every arrangement
- **WHEN** both sand tiles are read along the side they share
- **THEN** they are drawn on the same pixels of it, and on at least one

#### Scenario: Mud never hangs over the water
- **GIVEN** a cell of mangrove mud, and the eight cells round it water, sand or mud in every arrangement
- **WHEN** its mud tile and the sand tile under it are read
- **THEN** every pixel of the mud lies on a pixel of the sand

#### Scenario: A vein of rock
- **GIVEN** a row of single rock cells across whole sand
- **WHEN** they are drawn
- **THEN** they are one vein with a rim, which ends beside mud and goes on into shingle, its kin

#### Scenario: The last bar, solo
- **GIVEN** one offline player on the last bar with two of its three tides in
- **WHEN** the sand that is still dry is drawn
- **THEN** every dry cell touches the dry cells beside it, so the way along the bar can be read off the picture

#### Scenario: A row of bushes
- **GIVEN** five scrub cells in a row on the beach, with no other scrub beside them
- **WHEN** they are drawn
- **THEN** each is a whole bush by itself

#### Scenario: The top of the wave
- **GIVEN** a strip of beach one tile wide, and the eight frames of its foam
- **WHEN** the foam's reach up the sand is read where the strip goes on into the next cell
- **THEN** at least four pixels of sand are dry in every frame

#### Scenario: A point of a slab
- **GIVEN** a wide slab of rock on whole sand, with one single cell of rock against each of its sides
- **WHEN** they are drawn
- **THEN** each is a short point that widens into the slab and ends in a nose, less than half as large as the round end of a strip of sand

#### Scenario: No pebbles on a vein
- **GIVEN** a bank of rock on whole sand with a vein leaving by its straight side
- **WHEN** the pebbles at its foot are placed
- **THEN** the cell the vein leaves from has none, and the straight sides beside it may

### Requirement: A tide pool by the rock has a rim of stones
A tide pool with rock on any of its four sides, on the island as it was built, SHALL be drawn as still water in a ring of uneven stones, with gaps; any other pool SHALL keep its wet lip of sand and its three stones. The tide SHALL NOT change which of the two a pool shows. Drawing only: what a pool holds and gives is unchanged, and a solo player sees the same pools as any peer.

#### Scenario: Pools on a reef, solo
- **GIVEN** one offline player on a reef with tide pools in the shallows against its rock
- **WHEN** the island is drawn, dry and with the rock beside the pools under water
- **THEN** each pool shows the ring of stones both times, and no neck of sand joins it to the rock
