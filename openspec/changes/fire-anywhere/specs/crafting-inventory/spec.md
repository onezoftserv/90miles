# Spec Delta

## MODIFIED Requirements

### Requirement: Fire
A fire SHALL be a structure built from its recipe (3 driftwood + 1 tinder; 30 s by friction, less with a carried fire-lighting tool). When built it lights: players within 5 tiles get the fire-lit morale bonus (+5), and while lit it counts as company for the night morale drain within 5 tiles. It burns 360 s (12 in-game hours), or the burn time its recipe names (`burn_s`), then goes out as embers that are no company; any player can put it out with a 2 s interaction. A fire under a weather whose data puts fires out (the squall's `fire_extinguish_s`, 5 s) SHALL go out after that many seconds in a row in it. A lone player lights, keeps and loses a fire by the same rules.

#### Scenario: A lit fire keeps a solo player company
- GIVEN one offline player with morale 50 at night, 3 tiles from a fire they built
- WHEN 60 s pass
- THEN morale is still 50; after the fire is put out, 60 more seconds take morale to 45

#### Scenario: A fire burns out
- GIVEN a fire lit 360 s ago
- WHEN the next second passes
- THEN it is out and no longer counts as company

#### Scenario: A squall puts a solo player's fire out
- **GIVEN** one offline player's lit fire
- **WHEN** a squall falls on it for 4.9 s, stops, and then falls for 5 s in a row
- **THEN** the fire still burns after the first 4.9 s and is out after the 5 s

## ADDED Requirements

### Requirement: Ground craft
A recipe marked `ground_craft` whose output is a structure SHALL be made with no workbench: the player holds interact where they stand for the recipe's time (or the carried fast tool's time) with every input and tool in their own inventory, and the host puts the finished structure on the centre of the cell under them. The cell must be ground the recipe allows (never water) with no build site, raft or other structure within 1.5 tiles of its centre. The hold is offered only to the player themself, only while it can succeed, and only when no other interactable is in reach. Letting go or walking out of reach of where the press began makes nothing and spends nothing. When it completes the host takes the inputs, spends one use of the fast tool or, without one, the recipe's `ground_energy` from the player, and spawns the structure on every peer; a client never makes it itself. A ground recipe is never placed as a build site and never listed at a workbench. The fogatica (`small_fire.tres`) is the first: 2 driftwood and 1 tinder on beach, dune, rock, scrub or shingle; 12 s and 10 energy by friction, 1 s with a lighter, 10 s with flint and steel; a fire that burns 150 s and is removed when it goes out, leaving no embers. One offline player makes it alone.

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

### Requirement: Feeding a fire
A lit fire in its last `fire_low_s` (60) seconds SHALL burn low, and the host SHALL tell every peer so. A player carrying the feed item (`fire_feed_item_id`, driftwood) who holds interact on a low fire for `fire_feed_hold_s` (1 s) feeds it: the host takes one unit from that player and adds `fire_feed_s` (90 s) to the fire. A fire that is not low, or a player with no feed item, gets the put-out interaction as before. Feeding gives no morale and raises no smoke event. One player feeds a fire alone.

#### Scenario: Solo feeds a low fire
- **GIVEN** one offline player carrying 2 driftwood beside their fogatica with 60 s left
- **WHEN** they hold interact for 1 s
- **THEN** nothing is taken at 0.9 s; at 1 s they carry 1 driftwood and the fire has 150 s left and is no longer low

#### Scenario: A fire burning well is not fed
- **GIVEN** one offline player carrying driftwood beside a fire with 60.1 s left
- **WHEN** they look at what a press would reach
- **THEN** it is the put-out interaction

#### Scenario: A client sees a fire burn low and be fed
- **GIVEN** a host and a client beside the host's fire
- **WHEN** the fire reaches its last 60 s, and then the host feeds it from the client's player
- **THEN** the client's copy burns low and offers the client the feed, and after the feed it is not low and the client's driftwood is one less
