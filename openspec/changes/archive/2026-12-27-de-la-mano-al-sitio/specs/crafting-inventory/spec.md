## MODIFIED Requirements

### Requirement: A finished build puffs and lands
Where a build finishes, a ring of dust SHALL open and fade within about half a second, and the new structure's look SHALL land squashed and spring back to its own size in its place, without scaling the structure. Under the raft, which is drawn to one side of its cell, the ring SHALL open under the middle of its picture and as wide as it. A raft job's SHALL open where its frame stood, which is where the thing it made stands. A client SHALL draw it only when it saw the build under way.

#### Scenario: Solo rain catcher
- **WHEN** one player offline finishes a rain catcher
- **THEN** dust puffs where it was built and the catcher lands with a squash, back to its size within the puff's life

#### Scenario: A late joiner
- **WHEN** a client joins after a fire was built
- **THEN** it sees the fire with no puff

#### Scenario: Solo, the raft is done
- **WHEN** one player offline finishes the raft
- **THEN** the ring opens round the middle of the raft as it is drawn, and the raft lands without moving to either side

### Requirement: Setting a stack down
A player on an island and on their feet SHALL be able to set down the whole stack of one slot: it leaves their inventory and lies beside their feet, on the side they face where there is room, on the same kind of ground, clear of what already lies there, where any player takes it like anything else and crabs, gulls and raids find it. On every peer their body SHALL bend and the thing go down to the ground from their low hands on the side they face, never across the head or the face: beside them, before them, or behind their figure when they face away from us. Where it lies is the host's, by the way they last walked; a figure that its work has turned another way since SHALL turn to the side it lies on, so that hand, body and place agree on every peer. What a full bag lets fall goes down the same way. It lies as it was carried: its count, the uses left, its freshness, and what is tied up in a sealed bundle, which goes back in a bag whole or not at all. Food set down goes on spoiling at the pace it had in the bag. Taking back what was set down has none of the item's pick-up effects. The host checks and lays it; the request names a slot only. On a crossing, a rider aboard a deck that still floats (not tied down, not in the water) SHALL throw the stack over the side the same way, and it floats beside the deck (crossing "What the sea takes"); what never leaves a falling rider's hand (an item whose data sets `kept_overboard`: the knife, a sealed bundle) stays in the bag. Nothing is set down in deep water, by a player who is down, dead or captive, or who waits on the next shore, and never a keepsake or something worn. With exactly one player, offline, all of this is the same.

#### Scenario: Solo makes room
- **GIVEN** one offline player whose bag is at its weight limit with driftwood
- **WHEN** they set the driftwood down
- **THEN** the whole stack lies beside them and a rope now fits

#### Scenario: Solo, the ground is no icebox
- **GIVEN** one offline player with a food that has 50 s of freshness left
- **WHEN** they set it down and take it back 20 s later
- **THEN** it has 30 s left

#### Scenario: A client's bundle
- **GIVEN** a client with a sealed bundle in slot 1
- **WHEN** it asks to set slot 1 down
- **THEN** every peer sees one bundle lying there and knows its weight, and the host's player can take it whole

#### Scenario: Solo makes room at sea
- **GIVEN** one offline rider aboard the raft with every slot full, 3 nails in the first, and a coconut drifting by the rail
- **WHEN** they set the nails down
- **THEN** the 3 nails float beside the deck, nothing lies on it, and the coconut goes in the bag

#### Scenario: Solo keeps the knife
- **GIVEN** one offline rider aboard the raft
- **WHEN** they try to set the knife down, or anything while they are in the water
- **THEN** it stays in the bag and the line reads "En plena travesía no se puede."

#### Scenario: Solo, facing away
- **GIVEN** one offline player facing up, with nothing lying near
- **WHEN** they set a rope down
- **THEN** they bend, the rope lies beyond their feet and to one side, where it shows, and on its way down it is behind their figure

#### Scenario: Solo, after some work
- **GIVEN** one offline player who walked right to a tree and turned left to work at it
- **WHEN** they set a board down without another step
- **THEN** they turn right as they bend, and the board goes down from their right hand to lie on their right

#### Scenario: A full bag
- **GIVEN** a solo player facing right with no room in the bag
- **WHEN** something they made does not fit
- **THEN** they bend and it goes down from their right hand
