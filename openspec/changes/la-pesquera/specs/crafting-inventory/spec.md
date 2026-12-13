# Spec Delta

## ADDED Requirements

### Requirement: The spear in hand
While an item that spear-fishes is the item in a player's hand and they stand in shallows, brackish water or on a reef flat, interact SHALL offer a strike: a 3 s hold after which the host takes 2 energy and one use of it and, on 35% of strikes, adds one raw fish. It is offered only to that player, only while they can act, and only when nothing else is in reach; letting go early does nothing. A fish that does not fit is lost. Solo: one offline player fishes alone.

#### Scenario: Solo spears a fish
- **GIVEN** one offline player standing in the shallows with a spear (30 uses) in hand
- **WHEN** they hold interact 3 s and the dice bring a fish
- **THEN** they carry one raw fish, the spear has 29 uses and they have 2 less energy

#### Scenario: A missed strike still dulls the spear
- **GIVEN** the same player
- **WHEN** they hold interact 3 s and the dice bring nothing
- **THEN** they carry no fish and the spear has 29 uses

#### Scenario: The spear does nothing on dry sand
- **GIVEN** one offline player on the beach with a spear in hand
- **WHEN** they press interact
- **THEN** no strike is offered

### Requirement: The line in hand
While an item that line-fishes is the item in a player's hand and deep water lies within 2 tiles of where they stand, interact SHALL offer a cast of the line: an 8 s hold after which, on half the holds, the host adds one raw fish and takes one use of it; a hold with no fish costs nothing. It is offered only to that player, only while they can act, and only when nothing else is in reach; letting go early does nothing. A fish that does not fit is lost. Solo: one offline player fishes alone.

#### Scenario: Solo fishes from the shore
- **GIVEN** one offline player on a cell with deep water within 2 tiles and a fishing line (25 uses) in hand
- **WHEN** they hold interact 8 s and the dice bring a fish
- **THEN** they carry one raw fish and the line has 24 uses

#### Scenario: No bite costs nothing
- **GIVEN** the same player
- **WHEN** they hold interact 8 s and the dice bring nothing
- **THEN** the line keeps its uses and they carry no fish

#### Scenario: Far from deep water the line does nothing
- **GIVEN** one offline player inland, with no deep water within 2 tiles, and a line in hand
- **WHEN** they press interact
- **THEN** no cast is offered

### Requirement: The lure and Pesca shorten the wait
The line's hold SHALL be divided by the line-fishing rate of what the player carries (the lure: ×2) and both holds by the player's Pesca level, as the net's cast is. A catch SHALL count as Pesca practice.

#### Scenario: The lure halves the wait
- **GIVEN** one offline player at the water's edge with a line in hand and a lure in the bag, at Pesca level 0
- **WHEN** they hold interact
- **THEN** the cast takes 4 s

#### Scenario: A client's catch reaches the client
- **GIVEN** a host and a client whose player stands in the shallows with a spear in hand
- **WHEN** the host completes the client's strike and the dice bring a fish
- **THEN** the client's own copy of their bag holds the raw fish
