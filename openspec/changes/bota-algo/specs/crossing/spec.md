## MODIFIED Requirements

### Requirement: What the sea takes
When a rider goes from a deck into the water on a crossing, the host SHALL take the item in that rider's hand (the whole stack of their held slot) out of their inventory and set it afloat, unless the hand is empty or the item never drops (a keepsake, an item whose data sets `kept_overboard`, or gear the rider is wearing, whose slot may still be the selected one). The floating thing lies astern of the rider's deck in the lane they fell in, falls slowly further astern, and after the tuning's float time (6 s) sinks and is lost. A swimmer who comes within the touch distance takes it back with the uses and freshness it had; a rider aboard takes it with a short hold while it floats within reach of the deck. Riders who start a crossing in the water drop nothing. What a rider is given on a crossing and has no room for (an encounter's gift, a landed fish, fish pulled from a mat, what an item leaves when it is spent: crafting-inventory "A remainder with no room") SHALL float the same way beside their deck, theirs to take back by the same rules, and nothing given SHALL be lost unseen. What a rider throws over to make room (crafting-inventory "Setting a stack down") SHALL float the same way, with the splash of anything that falls in; its fish-out hold SHALL come before the lashing and the paddles, which are always in reach, SHALL give way to what the sea brings (flotsam, a leak, a fish on the line, a swimmer to pull, a fin), and is offered only while the bag has room for it. The host owns the floating things and the inventories and sends what floats with the crossing's play state; a client draws only valid rows. Every number is data (`overboard_tuning.tres`). Solo: the lone rider chases it by swimming or climbs back and lets it go; no rule needs a second rider.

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

#### Scenario: Solo, a gift and a full bag
- **GIVEN** one offline rider on a raft with every slot full
- **WHEN** they free the turtle
- **THEN** her net floats astern of the deck, and once they make room a hold on it puts it in the bag

#### Scenario: Solo throws a rope over beside a coconut
- **GIVEN** one offline rider at the rail with a full bag and a coconut and the rope they threw over both within reach
- **WHEN** they hold interact
- **THEN** the coconut goes in the bag and the rope floats on till it sinks

#### Scenario: Solo changes their mind
- **GIVEN** one offline rider at the stern rail who threw their pliers over 2 s ago
- **WHEN** they hold interact
- **THEN** the pliers are back in the bag with the uses they had, and nobody is tied down

#### Scenario: A mate wants it
- **GIVEN** two riders on a raft
- **WHEN** one throws a rope over and the other holds interact on it before it sinks
- **THEN** the rope is in the other's bag
