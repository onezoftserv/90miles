## MODIFIED Requirements

### Requirement: Buried caches
After an island is built, its keeper SHALL roll buried caches from `game/resources/buried_caches.tres` without changing the island's layout or hash: with the table's chance (0.6) the island gets up to the table's count (1) of caches, each on a beach cell reachable on foot from the first landing cell, at least 8 tiles of walking from it and more than 2 tiles from every spawn, palm, pick-up, tide pool, drinking spot, sign, hut cell, the workbench, the raft's site, the chest and the decor. A cache rolled on the arrow post's cell (journey "The arrow post") SHALL lie on the free dry cell beside it instead, and no other cache moves. The roll's seed is the layout's rows and the island's place in the journey, so every peer places the same caches with nothing sent. An off-graph layout (the secret cay) gets none. A cache shows as a patch of turned sand with two crossed sticks and takes interact: with nothing that digs in hand the hold is 6 s and costs the digger 5 energy; with a digging tool in hand it follows the tool's row (player-movement "The tool in hand"). The first completed hold opens it, on the host: two different rows of the table, picked by weight from a roll that depends only on the island and the cache, are laid beside the hole as ordinary pick-ups; the cache shows as an open hole, takes no more holds, and every client and every later joiner sees it open. A client never opens a cache by itself. Solo: one offline player finds and opens a cache alone, with or without a tool.

#### Scenario: Solo, bare hands
- **GIVEN** one offline player with 80 energy and nothing that digs, beside a buried cache
- **WHEN** they hold interact for 5.5 s, and then for 6 s
- **THEN** nothing happens the first time; the second time the cache is open, two different things from the table lie beside it and their energy is 75

#### Scenario: Solo, the shovel-oar
- **GIVEN** the same player with a shovel-oar selected
- **WHEN** they hold interact for 1.5 s
- **THEN** the cache is open, two things lie beside it, their energy is still 80 and the shovel-oar has one use fewer

#### Scenario: A cache opens once
- **GIVEN** an open cache
- **WHEN** the player holds interact on it again
- **THEN** nothing more is laid and nothing is paid

#### Scenario: The same sand for everyone
- **GIVEN** a host and a client on the same island, and a player who joins later
- **WHEN** the host digs a cache up for the client's player
- **THEN** the cache is on the same cell on both, it shows open on the client, its things lie on the client's sand too, and the joiner finds it open

#### Scenario: Free sand only
- **GIVEN** the sandbar and the coast cay with a table that always buries
- **WHEN** caches are rolled for 25 seeds each
- **THEN** every cache is on a beach cell at least 8 walking tiles from the landing and more than 2 tiles from everything that stands on the island

#### Scenario: The secret cay
- **GIVEN** the secret cay
- **WHEN** it is furnished
- **THEN** it has no buried cache
