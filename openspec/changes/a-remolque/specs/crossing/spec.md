## MODIFIED Requirements

### Requirement: Beaching by vessel
A crossing result SHALL beach a vessel at the next island's raft site only when its route's vessel is a raft kept on arrival, intact, or when a boat brought the party's raft in tow (escape-routes "A boat tows the raft"): then the raft SHALL be beached with the integrity, maximum, fittings, stove, cajón's load and one heavy find beside it that it had when the party landed, less the landing's own wear ("Lashing wear on arrival"). A raft that sailed goes first. A board, a car, swimmers or any other vessel never puts a raft there. A route whose vessel is lost on arrival, such as the board, leaves nothing on the beach. With exactly 1 player the same holds.

#### Scenario: Solo board rider leaves nothing behind
- **GIVEN** a 1-player run whose rider ends a board crossing with the board at 30
- **WHEN** the player arrives
- **THEN** the board is gone, the raft site is empty, and nothing is left to find

#### Scenario: A raft and a board arrive together
- **GIVEN** 2 riders who crossed by raft, ending at 70, and 1 by board, ending at 50
- **WHEN** they arrive
- **THEN** a raft at 70 stands at the raft site and no other vessel is beached

#### Scenario: Solo, a raft in tow
- **GIVEN** a 1-player run that left island 1 by a boat that tows, a finished raft at 90 of 100 standing there
- **WHEN** the player lands
- **THEN** the raft lies on the site at 60 of 100

## ADDED Requirements

### Requirement: The raft astern
While a boat that tows is whole, a finished raft stands on the island left and no living player is still ashore, every peer SHALL draw that raft on a rope behind the boat, in the frame its integrity has. It is drawing only: it has no body, takes no hit and carries nobody.

#### Scenario: Solo, drawn astern
- **GIVEN** exactly one player, offline, who left in the mended launch with a finished raft on the beach
- **WHEN** the crossing is under way
- **THEN** the raft is drawn behind the launch, and once the launch has broken it goes down with it (art-pass "A raft in tow goes down with its boat")
