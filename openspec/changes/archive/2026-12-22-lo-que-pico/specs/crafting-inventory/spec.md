## ADDED Requirements

### Requirement: What came of fishing is said
When a try at fishing by hand ends with no fish in the bag, the fisher's own notice row SHALL say why: the spear missed, nothing bit, the net came up empty, or there was no room and the catch lies at their feet. A bird that takes the fish off the line is named as any thief is. The host decides and tells the one player it concerns; nobody else sees it. With exactly 1 player, offline, it is the same and nothing is sent.

#### Scenario: Solo, a miss
- **GIVEN** one offline player in the shallows with a spear
- **WHEN** they hold the strike and the dice bring nothing
- **THEN** the notice row reads "Se te fue el pescao. Dale otra vez."

#### Scenario: Solo, a full bag
- **GIVEN** one offline player with no room in the bag
- **WHEN** the spear brings a fish
- **THEN** the fish lies at their feet and the notice row says so

#### Scenario: Only the fisher hears
- **GIVEN** a host and a client who fishes
- **WHEN** the client's strike misses
- **THEN** the client's screen says so and the host's does not

## MODIFIED Requirements

### Requirement: The net in hand
While an item that net-fishes is the item in a player's hand, interact SHALL do one of these where they stand, offered only to that player and only while they can act:
- **Throw**, when a thieving creature (a night raider or a night thief) that is not tangled is within the tuning's 4 tiles: a 0.4 s hold, pressed before anything else in reach. The host tangles the nearest such creature and every thieving creature within 2.5 tiles of it for 8 s, takes 3 uses off the net and turns what is left into the tangled net in the same slot with its uses; a net with no uses left is gone.
- **Cast**, otherwise, when they stand in shallows, brackish water or on a reef flat: a 5 s hold, pressed only when nothing else is in reach. The host takes 4 energy and one use and adds 0 to 3 raw fish by the tuning's weights, never more than the net's `catch_per_use`; fish that do not fit lie at their feet (lo-que-pico).
While the tangled net is in hand, interact SHALL offer untangling: an 8 s hold after which the slot holds the net again with the same uses. The tangled net neither casts nor throws. Letting go early does nothing and costs nothing. While one of these is offered the ground craft point is not. None needs a bench or a teammate. Solo: one offline player casts, throws and untangles alone.

#### Scenario: Solo casts in the shallows
- **GIVEN** one offline player on a reef standing in the shallows with a net (15 uses) in hand
- **WHEN** they hold interact 5 s and the dice are the best
- **THEN** they carry 3 raw fish, the net has 14 uses and they have 4 less energy

#### Scenario: A hold cut short
- **GIVEN** the same player
- **WHEN** they hold interact 4.7 s and let go
- **THEN** nothing is caught and the net is as it was

#### Scenario: Solo nets a pack
- **GIVEN** one offline player on a beach with a net in hand, a raid crab 2 tiles away, another beside it and a third 12 tiles away
- **WHEN** they hold interact 0.4 s
- **THEN** the two near crabs are tangled for 8 s and the far one is not, and the slot holds a tangled net with 12 uses

#### Scenario: Untangling
- **GIVEN** a player with the tangled net (12 uses) in hand
- **WHEN** they hold interact 8 s
- **THEN** the slot holds a net with 12 uses

### Requirement: The spear in hand
While an item that spear-fishes is the item in a player's hand and they stand in shallows, brackish water or on a reef flat, interact SHALL offer a strike: a 3 s hold after which the host takes 2 energy and one use of it and, on 35% of strikes, adds one raw fish. It is offered only to that player, only while they can act, and only when nothing else is in reach; letting go early does nothing. A fish that does not fit lies at their feet (lo-que-pico). Solo: one offline player fishes alone.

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
While an item that line-fishes is the item in a player's hand deep water lies within 2 tiles of where they stand, and they stand still on land or in the shallows (not swimming, and not walking unless interact is already held), interact SHALL offer a cast of the line: an 8 s hold after which, on half the holds, the host adds one raw fish and takes one use of it; a hold with no fish costs nothing. It is offered only to that player, only while they can act, and only when nothing else is in reach; letting go early does nothing. A fish that does not fit lies at their feet (lo-que-pico). Solo: one offline player fishes alone.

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

#### Scenario: Solo walks the shore with the line in hand
- **GIVEN** one offline player in the shallows by deep water with the line in hand
- **WHEN** they walk, or swim out over the deep
- **THEN** no cast is offered; standing still in the shallows offers it again
