## MODIFIED Requirements

### Requirement: Ground craft
A recipe marked `ground_craft` whose output is a structure SHALL be made with no workbench: the player holds interact where they stand for the recipe's time (or the carried fast tool's time) with every input and tool in their own inventory, and the host puts the finished structure on the centre of the cell under them. The cell must be ground the recipe allows (never water) with no build site, raft or other structure within 1.5 tiles of its centre. The hold is offered only to the player themself, only while it can succeed, and only when no other interactable is in reach. Letting go or walking out of reach of where the press began makes nothing and spends nothing. When it completes the host takes the inputs, spends one use of the fast tool or, without one, the recipe's `ground_energy` from the player, and spawns the structure on every peer; a client never makes it itself. A ground recipe is never placed as a build site and never listed at a workbench. The fogatica (`small_fire.tres`) is the first: 2 driftwood and 1 tinder on beach, dune, rock, scrub, shingle, hammock, cliff or the buoy's steel deck (a cliff cell is ground a player walks on, and a fire is no obstacle, so it closes no way; there it is the cliff fire of escape-routes); 12 s and 10 energy by friction, 1 s with a lighter, 10 s with flint and steel; a fire that burns 150 s and is removed when it goes out, leaving no embers. One offline player makes it alone.

#### Scenario: Solo makes a fogatica on a reef
- **GIVEN** one offline player on a generated reef who picked up 2 driftwood and 1 dry grass there and stands on the beach, with morale 50
- **WHEN** they hold interact for 12 s
- **THEN** there is no fire at 11.9 s; at 12 s a lit fire stands on the centre of their cell, the 2 driftwood and the dry grass are gone, they paid 10 energy and morale is 55

#### Scenario: Solo with a lighter
- **GIVEN** the same player also carrying a lighter with 20 uses
- **WHEN** they hold interact for 1 s
- **THEN** the fire burns, the lighter has 19 uses and no energy was paid

#### Scenario: Not in water and not on the raft's site
- **GIVEN** one offline player carrying the fogatica's inputs
- **WHEN** they stand in the shallows, on the raft's build site, or one tile from it, and hold interact for 13 s
- **THEN** no fire is made and nothing is spent; on the site the press goes to the site

#### Scenario: Walking off drops the hold
- **GIVEN** one offline player 6 s into the hold
- **WHEN** they move 3 tiles away and keep holding for 7 s more
- **THEN** no fire is made and nothing is spent

#### Scenario: The bench is still the bench
- **GIVEN** one offline player carrying 3 driftwood and 1 dry grass beside a workbench
- **WHEN** they press interact
- **THEN** the press goes to the bench, whose list offers the fire and not the fogatica

#### Scenario: A fogatica leaves nothing
- **GIVEN** one offline player's fogatica lit 149.9 s ago
- **WHEN** 0.1 s more passes
- **THEN** it is out and gone, and another can be made on the same cell

#### Scenario: A client makes one
- **GIVEN** a host and a client whose player carries the fogatica's inputs on open beach
- **WHEN** the host completes that player's hold
- **THEN** one lit fire stands there on both peers and the client's inventory shows the inputs gone

#### Scenario: Solo lights one on the cliff
- **GIVEN** one offline player on a generated rocky key's cliff top with 2 driftwood and 1 dry grass
- **WHEN** they hold interact for the recipe's time
- **THEN** a lit fogatica stands on that cliff cell

#### Scenario: Solo on the buoy
- **GIVEN** one offline player on the steel deck, clear of the raft's site, with 2 driftwood and 1 dry grass
- **WHEN** they hold interact for the recipe's time
- **THEN** a lit fogatica stands on their cell and the materials are gone
