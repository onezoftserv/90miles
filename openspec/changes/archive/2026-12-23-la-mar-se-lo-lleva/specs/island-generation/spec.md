## MODIFIED Requirements

### Requirement: Tracks in the sand
An island on the journey's graph SHALL have, with the chance in `trail_tuning.tres`, one trail: 3 to 5 track marks along a walked way on dry ground from a start at least `min_walk_tiles` from the landing to an end, and one of three ends (a catch, an ambush, the island's buried cache where it has one). The trail SHALL be worked out after the island is built, from the layout's rows and the island's place in the journey alone, so every peer has the same trail with nothing sent; the layout and its hash are unchanged. By day (`phases`) the first mark shows, and a living player within `reveal_tiles` of the newest mark finds the next; with every mark found, a living player within `reveal_tiles` of the end ends the trail. At night no mark shows and nothing is found. A mark under water (the king tide) does not show, and nothing is found while the newest mark is, nor the last mark while the trail's end is; once dry they are as they were. The weather `washed_weather_id` removes the trail for good. The host alone decides what is found and tells each client; a joiner gets the state after its island has loaded. Solo: one offline player follows it alone, and nothing is sent.

#### Scenario: The same trail on every peer
- **GIVEN** any island of the game at journey places 1 to 8
- **WHEN** its trail is planned twice
- **THEN** both plans agree on whether there is one, on every mark and on the end; every mark and the end are on dry ground; a cache trail ends on the island's buried cache; over all of them trails are common, not universal, and both catches and ambushes occur

#### Scenario: Solo follows the marks
- **GIVEN** one offline player on an island with a 3-mark catch trail, by day
- **WHEN** they stand where the third mark will be, then walk to the first mark, the second, and to within 2 tiles of the end
- **THEN** nothing is found out of order; the second and third marks are found in turn; a hutía stands at the end from the moment the third is found; the trail is finished and no message was sent

#### Scenario: Night and squall
- **GIVEN** the same trail with one mark found
- **WHEN** the player stands on it at night, then by day, then a squall comes
- **THEN** nothing is found and nothing shows at night; the next mark is found by day; after the squall no mark shows and nothing more is ever found

#### Scenario: An ambush
- **GIVEN** one offline player at the end of an ambush trail
- **WHEN** the trail ends
- **THEN** two raid crabs are out beside the end, released and going for that player; once their time is up they go home and are removed

#### Scenario: A client
- **GIVEN** a client's copy of a 3-mark trail
- **WHEN** the host's state (3 found, not ended) arrives, then (ended, washed)
- **THEN** it shows 3 marks by day, then none, and it never brings a creature out itself

#### Scenario: The king tide over a track
- **GIVEN** one offline player on a king-tide run whose first mark lies on sand the tide floods
- **WHEN** they stand on it with the tide in, and again by day with the tide out
- **THEN** no mark shows and nothing is found under the water, and the next mark is found on the dry sand

### Requirement: Buried caches
After an island is built, its keeper SHALL roll buried caches from `game/resources/buried_caches.tres` without changing the island's layout or hash: with the table's chance (0.6) the island gets up to the table's count (1) of caches, each on a beach cell reachable on foot from the first landing cell, at least 8 tiles of walking from it and more than 2 tiles from every spawn, palm, pick-up, tide pool, drinking spot, sign, hut cell, the workbench, the raft's site, the chest and the decor. A cache rolled on the arrow post's cell (journey "The arrow post") SHALL lie on the free dry cell beside it instead, and no other cache moves. The roll's seed is the layout's rows and the island's place in the journey, so every peer places the same caches with nothing sent. An off-graph layout (the secret cay) gets none. A cache shows as a patch of turned sand with two crossed sticks and takes interact: with nothing that digs in hand the hold is 6 s and costs the digger 5 energy; with a digging tool in hand it follows the tool's row (player-movement "The tool in hand"). The first completed hold opens it, on the host: two different rows of the table, picked by weight from a roll that depends only on the island and the cache, are laid beside the hole as ordinary pick-ups; the cache shows as an open hole, takes no more holds, and every client and every later joiner sees it open. A cache under water (the king tide) SHALL neither show nor take a hold until its cell is dry again. A client never opens a cache by itself. Solo: one offline player finds and opens a cache alone, with or without a tool.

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

#### Scenario: The king tide over a cache
- **GIVEN** one offline player on a king-tide run whose cache lies on sand the tide floods
- **WHEN** the tide comes in, and then goes out at dusk
- **THEN** the cache is neither seen nor offered while it is in, and both once it is out
