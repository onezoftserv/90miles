## MODIFIED Requirements

### Requirement: What the sea takes
When a rider goes from a deck into the water on a crossing, the host SHALL take the item in that rider's hand (the whole stack of their held slot) out of their inventory and set it afloat, unless the hand is empty or the item never drops (a keepsake, an item whose data sets `kept_overboard`, or gear the rider is wearing, whose slot may still be the selected one). The floating thing lies astern of the rider's deck in the lane they fell in, falls slowly further astern, and after the tuning's float time (6 s) sinks and is lost. A swimmer who comes within the touch distance takes it back with the uses and freshness it had; a rider aboard takes it with a short hold while it floats within reach of the deck. Riders who start a crossing in the water drop nothing. The host owns the floating things and the inventories and sends what floats with the crossing's play state; a client draws only valid rows. Every number is data (`overboard_tuning.tres`). Solo: the lone rider chases it by swimming or climbs back and lets it go; no rule needs a second rider.

#### Scenario: Solo falls in and the item floats astern
- **GIVEN** one offline rider on a raft holding a rope
- **WHEN** they are thrown into the water
- **THEN** the rope is gone from their inventory, one thing floats astern of the deck in the lane they fell in, and their line says it slipped their hand

#### Scenario: Solo climbs back and it sinks
- **GIVEN** that rope afloat
- **WHEN** 6 s pass without the swimmer touching it
- **THEN** nothing floats, the rope is not in the inventory, and the line says the sea took it

#### Scenario: Solo chases it
- **GIVEN** a machete with 7 uses left afloat
- **WHEN** the swimmer reaches it
- **THEN** the machete is back in their inventory with 7 uses left and nothing floats

#### Scenario: The knife and keepsakes stay
- **GIVEN** one offline rider holding the knife
- **WHEN** they fall in
- **THEN** the knife is still in their inventory and nothing floats

#### Scenario: A mate fishes it out
- **GIVEN** two riders on a raft, one at the stern, the other falling in beside them with a rope in hand
- **WHEN** the one aboard holds interact on the floating rope for the fish-out hold
- **THEN** the rope is in that rider's inventory

#### Scenario: A worn life vest stays on
- **GIVEN** one offline rider wearing the life vest, with its slot still selected
- **WHEN** they are thrown into the water
- **THEN** the vest is still worn and nothing floats; carried in hand and not worn, it floats astern like anything else
