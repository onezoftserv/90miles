## MODIFIED Requirements

### Requirement: The journey's data
The run's journey SHALL be data in `game/resources/journey.tres`: the islands in order (a handmade layout id or a chain id each, the journey's main line), the miles from Cuba at each, the total (90), the acts and the island index the ramp starts from. `Journey` reads it and nothing else decides where island `n` is: the island after it, its mile, its ramp stage (0 up to the ramp's first index, then one more per island) and its act. Shipped: sandbar 0, coast cay 6, four `reef_traps` cays at 20, 35, 50 and 66, land at 90; stages 0, 0, 1, 2, 3, 4. Adding or swapping a stop is a data edit. The lookups never read the party size, so with exactly 1 player they are the same.

los-rumbos: each stop MAY be a pool (`stops`, one `JourneyStopData` per island: the islands it may hold, a weight each and how many a run is offered, 2 unless set). The run seed deals each stop's offers: that many distinct options drawn by weight, in integer thousandths, without replacement, from the SHA-256 stream of the seed, the stop's index and the journey's own stage name (IslandSeeds), so the deal depends on nothing else, every peer deals the same with nothing sent and no island's generation moves. The first offer is the stop's default. Run seed 0 deals the main line first, then the pool in order. A stop offered more than one island is a fork. With no stops (or not one per island) every stop holds its main line alone, as before; the shipped journey has none until a change adds a fork.

#### Scenario: Solo reads the journey
- **GIVEN** a 1-player run, offline
- **WHEN** the journey is asked about island 3
- **THEN** it is `reef_traps` at mile 20, stage 1, in the act "El arrecife", and the island after it is `reef_traps`

#### Scenario: Past the last island
- **GIVEN** the shipped journey of 6 islands
- **WHEN** the journey is asked for the island after island 6
- **THEN** there is none, and the mile past it is 90

#### Scenario: A line has no fork
- **GIVEN** the shipped journey, which has no stops
- **WHEN** island 4 is asked for its offers for any run seed
- **THEN** it offers `reef_traps` alone and is no fork

#### Scenario: The seed deals a fork
- **GIVEN** a journey whose stop 2 may hold `chain_b` or `chain_c` and offers 2
- **WHEN** two peers ask stop 2's offers for run seed 7
- **THEN** both get the same two islands in the same order, every time, and stop 2 is a fork

#### Scenario: Seed 0 is the island as drawn
- **GIVEN** the same journey
- **WHEN** stop 2's offers are asked for run seed 0
- **THEN** they are the main line first, then the pool's next option

#### Scenario: Weights deal more often
- **GIVEN** a stop of three options weighing 1, 1 and 0 that offers 1
- **WHEN** its offers are dealt for run seeds 1 to 200
- **THEN** the third option is never offered and each of the others is offered at least 60 times

### Requirement: Travel follows the journey
An island that is the journey's island at its index SHALL lead to the journey's next island at the next index, whatever its layout names; a chain is generated from the run seed and that index (island-generation). los-rumbos: an island its stop may hold is on the journey, and when the next stop is a fork it leads to the party's heading there ("The heading at a fork"). An island that is not on the journey at its index (a test fixture, a dev scene) follows its layout's `next_island`, and an off-graph cay that names none returns to the journey: it leads to the island after the one it was reached from (the heading, at a fork). Capture releases (guardacostas-capture) follow the same rule; a restart replays the previous island the party stood on. With exactly 1 player, offline, the player's crossing ending is the whole condition, as before.

#### Scenario: Solo leaves the coast cay
- **GIVEN** a 1-player run, offline, with run seed 1 on the coast cay (island 2)
- **WHEN** the player's raft crossing ends with them alive
- **THEN** island 3 of `reef_traps` for run seed 1 loads, the history's index is 3, and the run goes on

#### Scenario: The secret cay returns to the journey
- **GIVEN** a 1-player run that reached the secret cay from the sandbar (index 1)
- **WHEN** the player's crossing from the cay ends
- **THEN** the coast cay loads as island 2

#### Scenario: A fixture island keeps its own next island
- **GIVEN** a test layout that is not on the journey and names `chain_b` next
- **WHEN** the party leaves it
- **THEN** `chain_b` loads

#### Scenario: A fork leads to the heading
- **GIVEN** a 1-player run, offline, on island 1 of a journey whose stop 2 offers `chain_b` then `chain_c`, the player having turned the heading to `chain_c`
- **WHEN** the player's crossing ends with them alive
- **THEN** `chain_c` loads as island 2

## ADDED Requirements

### Requirement: The heading at a fork
The party SHALL have one heading at each fork, the host's, which every peer keeps: the island every crossing that leaves the island before the fork goes to, by any route, because a session runs one live island. Unchosen it is the stop's first offer; a heading the run is not offered there counts as unchosen. Any player turns it, on the host, to the fork's next offer in the order they were dealt (wrapping), and every peer hears the new heading at once with the player who turned it. The first crossing that leaves the island (any route) holds the heading until the next island loads; a turn while it holds is refused. A player who joins or rejoins hears the headings and whether this island's holds with the world state; an island id a stop cannot hold is dropped. The heading never changes what a stop offers, the miles, the stages or the acts. With exactly 1 player, offline, the lone player turns it under the same rule.

#### Scenario: Solo turns and sails
- **GIVEN** a 1-player run, offline, on an island with a fork ahead offering A then B
- **WHEN** the player turns the heading once and then launches the raft
- **THEN** the heading is B, it holds once the crossing leaves, a second turn is refused, and B loads as the next island

#### Scenario: A client turns the heading
- **GIVEN** a 2-player run on an island with a fork ahead
- **WHEN** the client's player turns the heading at the post
- **THEN** the host turns it, both peers hold the new heading, and both name the client's player as the one who turned it

#### Scenario: A joiner hears the heading
- **GIVEN** a host whose party turned the heading of the fork ahead to its second offer
- **WHEN** a player joins
- **THEN** the joiner's heading for that fork is the second offer

#### Scenario: The next island frees the heading
- **GIVEN** a party whose heading held when its raft left
- **WHEN** the next island loads with a fork ahead of it
- **THEN** that fork's heading can be turned

### Requirement: The arrow post
An island with a fork ahead SHALL have the arrow post: a driftwood arrow nailed to a post on the free dry cell nearest the raft site at least 3 cells from it (the solo spawn, then the landing, on an island with no site), from the cells a player can walk to from the landing, ties to the upper and then the left cell, so every peer puts it on the same cell with nothing sent; no NPC stands on that cell. Holding interact at it for 0.6 s turns the heading. Its prompt is "Cambiar rumbo" with the heading now ("[E] Cambiar rumbo (ahora: El cayo del arrecife)"), and its board points left for the first offer and right for the second, alternating. While the heading holds it cannot be used. An island with no fork ahead has no post. Three seconds after the party lands on an island with a fork ahead, each peer's notice row names the islands offered and the arrow; a turn is told on every peer ("<name> cambió el rumbo: …", "Rumbo: …" to the player who turned it), and once the heading holds, a player still ashore reads where the party went. Drawing and words are client-side and change nothing. With exactly 1 player the post and its words are the same.

#### Scenario: Solo finds the post
- **GIVEN** a 1-player run, offline, landing on an island with a fork ahead
- **WHEN** the island loads
- **THEN** the post stands at least 3 cells from the raft site on a dry cell the player can walk to, its prompt names the first offer, and the notice row names both offers

#### Scenario: No fork, no post
- **GIVEN** an island whose next stop offers one island
- **WHEN** it loads
- **THEN** it has no arrow post
