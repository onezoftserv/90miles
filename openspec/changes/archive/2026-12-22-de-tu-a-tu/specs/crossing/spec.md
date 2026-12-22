## MODIFIED Requirements

### Requirement: A broken raft floats once more
While a raft's shared deck lies broken (not a boat, a board or a swimmers' route), a rider in the water who is alive and carries `refloat_count` (2) of `refloat_item` (driftwood) SHALL be offered "Reflotar la balsa" at the sunk deck. Holding interact for `refloat_hold_s` (4 s) makes the host take the 2 pieces and float the raft again at `refloat_integrity` (20, never above its maximum): its deck is back under the riders with its toldo's shade and no leaks, nobody clings to its tubes any more, and riders climb aboard as usual. A raft floats again once a crossing; a second break is final. Driftwood a swimmer takes from the flotsam counts. When the raft breaks and can float again, the crossing's line says how ("¡Se desbarató la balsa! Con 2 maderas se reflota, una vez na' más.") for twice a warning line's time; when it floats, the line says so ("¡Flota otra vez! Súbete, que no aguanta mucho."). Clients float the raft when the host's vessel value comes back above 0, and a joiner's snapshot carries whether the raft was floated already. Values live in `crossing_tuning.tres`. Solo: the lone rider floats the raft with their own wood and climbs back alone.

#### Scenario: Solo rider floats the raft
- GIVEN a 1-player run whose raft broke at sea, its rider in the water carrying 3 driftwood
- WHEN the rider holds interact for 4 s at the sunk deck
- THEN the raft floats at integrity 20, the rider carries 1 driftwood, the deck stands again, and a 3 s hold at its edge brings the rider aboard

#### Scenario: Not enough wood
- GIVEN a broken raft whose only rider in the water carries 1 driftwood
- WHEN the rider holds interact at the sunk deck
- THEN no re-float is offered, the raft stays broken and the rider keeps the piece

#### Scenario: Wood from the sea
- GIVEN a broken raft whose rider in the water carries 1 driftwood
- WHEN a driftwood piece drifts by and the swimmer touches it, and then holds interact for 4 s at the deck
- THEN the swimmer took the piece and the raft floats again

#### Scenario: Only a raft
- GIVEN a broken fishing boat, a swimmers' route and a sunk board, each with a rider carrying 2 driftwood
- WHEN the crossing runs on
- THEN none of them is offered a re-float

#### Scenario: Both peers see it
- GIVEN a host and a client whose raft broke at sea, the client in the water with 2 driftwood
- WHEN the client holds interact for 4 s at the sunk deck
- THEN the host floats the raft at 20 and takes the client's wood, and the client shows the deck back and the raft floated once

#### Scenario: A joiner after a second break
- GIVEN a raft floated once that broke again
- WHEN a player joins mid-crossing
- THEN the joiner's raft is broken, floated once already, and offers no re-float
