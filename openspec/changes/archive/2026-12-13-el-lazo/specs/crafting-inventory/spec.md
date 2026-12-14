# crafting-inventory (el-lazo)

## ADDED Requirements

### Requirement: Setting a trap
While an item that traps (the `TRAP` capability and at least one creature in its `trap_catches`) is the item in a player's hand and they stand on beach, dune or scrub, interact SHALL offer to set it: a 1.5 s hold after which the host takes the item out of that slot and lays it where the player stands. It is offered only to that player, only while they can act, and only when nothing else is in reach; letting go early does nothing. Solo: one offline player sets a trap alone.

#### Scenario: Solo sets the snare on the beach
- **GIVEN** one offline player on a reef's beach with a snare of 7 uses in hand and nothing else in reach
- **WHEN** they hold interact for 1.5 s
- **THEN** the snare is no longer in their bag and a snare lies where they stood

#### Scenario: Not in the water, not with any tool
- **GIVEN** one offline player with a snare in hand standing in the shallows, then with a knife in hand on the beach
- **WHEN** interact is offered
- **THEN** neither offers to set a trap

### Requirement: The net is set only on the sand
An item that both net-fishes and traps (the cast net) SHALL keep its net verbs first: thrown at a thief in range, cast in the shallows, and set only on beach, dune or scrub with no thief in range. Solo: the same with one player.

#### Scenario: The net is set only on the sand
- **GIVEN** one offline player with the net in hand
- **WHEN** they stand in the shallows, then on the beach, with no thief in range
- **THEN** the shallows offer the cast and the beach offers to set it

### Requirement: A set trap is a pick-up
A set trap SHALL lie as an ordinary pick-up of its item carrying the uses it had, shown to every client. Anyone SHALL take it back with a press and get those uses; a trap taken back stops counting its night. Solo: the one player takes it back alone.

#### Scenario: Taking it back keeps its uses
- **GIVEN** a set snare of 7 uses lying on the beach
- **WHEN** the player presses interact on it
- **THEN** a snare of 7 uses is back in their bag

### Requirement: The night a trap counts
The host SHALL count the seconds of night each set trap lies on the ground, and note every creature of its `trap_catches` that comes within 8 tiles of it during that night, looking once a second. Only a noted creature can be caught. Solo: the same with one player.

#### Scenario: No crab came near
- **GIVEN** a snare set through a whole night with no creature of its list within 8 tiles
- **WHEN** dawn comes
- **THEN** nothing lies beside it and it keeps its uses

### Requirement: The dawn's catch
At the step from night to dawn, a trap that lay through at least 60 s of night and noted a creature SHALL catch one of the noted creatures on the tuning's half of dawns times the Pesca luck of whoever set it: that creature's loot lies beside the trap as a pick-up taken with a 1 s hold, shown to every client. A trap that lay through less night catches nothing. Every trap's night and visits then start again. Solo: one offline player empties the trap alone.

#### Scenario: A crab by the snare at night is a crab at dawn
- **GIVEN** a snare of 7 uses set on the beach, and a land crab within 8 tiles of it during 60 s of night
- **WHEN** dawn comes and the dice fall under the chance
- **THEN** one raw crab lies beside the snare, taken with a 1 s hold, and the snare has 6 uses

#### Scenario: A short night catches nothing
- **GIVEN** a snare set 30 s before dawn with a land crab beside it
- **WHEN** dawn comes
- **THEN** nothing lies beside it

### Requirement: A catch wears the trap
Each catch SHALL take one use off the trap that made it; a trap with no use left is gone and its catch stays. Waiting wears nothing. Solo: the same with one player.

#### Scenario: The last use
- **GIVEN** a snare with 1 use left that catches a crab at dawn
- **WHEN** the dawn's catch is laid
- **THEN** the snare is gone and the raw crab lies where it was

### Requirement: A trap's catch is practice
Taking a raw crab out of a trap (a pick-up with a take hold) SHALL be Pesca practice for a trap's catch, like a lobster's. A crab killed with a weapon drops its loot with no hold and is no practice. Solo: the one player practises alone.

#### Scenario: The catch is practice
- **GIVEN** a raw crab beside a snare after a dawn
- **WHEN** the player takes it
- **THEN** they gain Pesca practice for a trap's catch
