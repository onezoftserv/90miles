## ADDED Requirements

### Requirement: The edge of the map
A player's own movement (steps, strokes, dives, the current's drift and the hurricane's push) SHALL NOT take them nearer than half a tile to the edge of the ground their camera is kept inside: the island's map, or the sea of the crossing they ride. The host applies it to every player and a client to its own predicted player, from the same ground, so both stop at the same place. A captive carried by the soldiers is not held. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, swimming out to sea
- **GIVEN** one offline player with energy, swimming west beside the west side of the island's map
- **WHEN** they keep swimming west for 6 s
- **THEN** they are half a tile from the edge, in the picture, and can swim back east

#### Scenario: The hurricane blows them out
- **GIVEN** one offline player in the water on the storm's lee side while the hurricane pushes them west
- **WHEN** the wind takes them to the edge of the map
- **THEN** they stop there, still in the picture

#### Scenario: A friend at the edge
- **GIVEN** a host and a client whose player swims at the edge of the map
- **WHEN** they keep swimming at it
- **THEN** the host and the client show them at the same place, half a tile from the edge

#### Scenario: Hauled off by the boat
- **GIVEN** a captive sitting in the soldiers' dinghy
- **WHEN** it leaves past the edge of the map
- **THEN** the captive goes with it
