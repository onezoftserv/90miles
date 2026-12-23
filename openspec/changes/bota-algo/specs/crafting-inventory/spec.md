## MODIFIED Requirements

### Requirement: Setting a stack down
A player on an island and on their feet SHALL be able to set down the whole stack of one slot: it leaves their inventory and lies beside their feet, on the same kind of ground, clear of what already lies there, where any player takes it like anything else and crabs, gulls and raids find it. It lies as it was carried: its count, the uses left, its freshness, and what is tied up in a sealed bundle, which goes back in a bag whole or not at all. Food set down goes on spoiling at the pace it had in the bag. Taking back what was set down has none of the item's pick-up effects. The host checks and lays it; the request names a slot only. On a crossing, a rider aboard a deck that still floats (not tied down, not in the water) SHALL throw the stack over the side the same way, and it floats beside the deck (crossing "What the sea takes"); what never leaves a falling rider's hand (an item whose data sets `kept_overboard`: the knife, a sealed bundle) stays in the bag. Nothing is set down in deep water, by a player who is down, dead or captive, or who waits on the next shore, and never a keepsake or something worn. With exactly one player, offline, all of this is the same.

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

### Requirement: A full bag says so
Over a thing that would put an item in the player's bag, the prompt SHALL add a row while the bag has no room for it: "No te cabe: suelta algo con [G]." for the slots, "Pesa mucho: suelta algo con [G]." for the weight, with the give button's name on the device in use. A sealed bundle on the ground counts with what is tied up in it. Aboard a deck at sea the lashing or a paddle is always within reach and takes the press; under its prompt a row SHALL name the item that goes by, or floats beside the deck, and would have had the press with room in the bag, for as long as it is within reach: "Coco: no te cabe. Suelta algo con [G]." or "Coco: pesa mucho. Suelta algo con [G]."; none for a plank, a bottle with a note or somebody to help, which go in no bag, and none for what a rider threw over. Clean water drawn in cups (a well, the quarry's pit, a rain catcher, a still) is then drunk on the spot by a thirsty player, with the cup's effect and one cup spent, and the row says "No te cabe: lo bebes aquí."; the pool's never is. A thing the bag has no room for gives up the button to anything else within reach that the player can use, whatever the priority or the distance of either; alone, it keeps its prompt and its row. One offline player is the same.

#### Scenario: Solo with every slot taken
- **GIVEN** one offline player with no free slot beside a rope on the ground
- **WHEN** the prompt is drawn, then they press
- **THEN** it reads "No te cabe: suelta algo con [G]." under the rope's name, and the rope stays where it lies

#### Scenario: Solo dying of thirst at the well
- **GIVEN** one offline player with no free slot and thirst 40 at the lighthouse well
- **WHEN** they hold interact
- **THEN** their thirst is 70, no cup is in the bag and the bucket has gone down

#### Scenario: The pool is not for that
- **GIVEN** one offline player with no free slot and thirst 10 at the hotel's pool
- **WHEN** they hold interact
- **THEN** nothing is drawn and nothing is drunk

#### Scenario: Solo, a log in the raft's site
- **GIVEN** one offline player with a full bag, standing nearer to a log on the ground than to the raft's site it lies in
- **WHEN** they look at the prompt and hold interact
- **THEN** it names the raft's site, and the raft gets built

#### Scenario: Solo, a coconut drifts by a full bag
- **GIVEN** one offline rider at the rail with no free slot
- **WHEN** a coconut drifts within reach
- **THEN** the press is for the paddle or the lashing, and the prompt adds "Coco: no te cabe. Suelta algo con [G]."; with a slot free the press takes the coconut and nothing is added
