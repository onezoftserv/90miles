## ADDED Requirements

### Requirement: A home range given by a set piece
A creature a set piece spawns MAY be given a post and a home range of its own, in tiles, by that set piece; a range of its own SHALL take the place of its data's (`prowl_tiles`) wherever its machine reads a home range. A reef shark given one (the floating cooler's two sharks: the cooler's cell as post, 4 tiles; island-generation "The floating cooler") draws its patrol goals within that range of its post, only where the water it keeps to joins its own, as the bull shark keeps to its river; everything else of its machine is the reef shark's as it is: it still investigates a swimmer within 8 tiles, may follow a swimmer out of the range while it circles them, strikes only a swimmer who is bleeding or below 20 energy, and comes back to patrol round its post when it gives a swimmer up. A reef shark with no range of its own keeps its patrol untied to its post (creatures-ai "Bull shark in the river"), and no creature's data changes. Only the host runs it; one offline player is the host.

#### Scenario: Solo, the sharks round the cooler
- **GIVEN** one offline player on land, a reef shark posted on a deep-water cell with a home range of 4 tiles, nobody swimming
- **WHEN** 60 s pass
- **THEN** every patrol goal it drew was within 4 tiles of its post

#### Scenario: A clean swimmer at the cooler
- **GIVEN** one offline player swimming clean at energy 100 beside the post of a reef shark with a home range of 4 tiles
- **WHEN** the shark's circle ends
- **THEN** the player is not struck and the shark goes back to patrolling round its post

#### Scenario: A tired swimmer at the cooler
- **GIVEN** the same player at energy 19, beside the post, the shark circling them for 6 s
- **WHEN** 6.1 s pass
- **THEN** the player is struck once for 25 damage and bleeds

#### Scenario: The data is untouched
- **GIVEN** a reef shark spawned by the island's own spawn rule
- **WHEN** its patrol goals are drawn
- **THEN** they are drawn round where it swims, as before, and the reef shark's data names no home range
