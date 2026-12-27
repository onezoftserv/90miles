# journey Specification

## Purpose

TBD - created by archiving change la-travesia. Update Purpose after archive.

## Requirements

### Requirement: The journey's data
The run's journey SHALL be data in `game/resources/journey.tres`: the islands in order (a handmade layout id or a chain id each, the journey's main line), the miles from Cuba at each, the total (90), the acts and the island index the ramp starts from. `Journey` reads it and nothing else decides where island `n` is: the island after it, its mile, its ramp stage (0 up to the ramp's first index, then one more per island) and its act. Shipped: the sandbar at mile 0, the coast cay at 6, three `reef_traps` cays at 20, 35 and 52, the final bar (`final_sandbar`) at 70, land at 90; stages 0, 0, 1, 2, 3, 4. Adding or swapping a stop is a data edit. The lookups never read the party size, so with exactly 1 player they are the same.

los-rumbos: each stop MAY be a pool (`stops`, one `JourneyStopData` per island: the islands it may hold, a weight each and how many a run is offered, 2 unless set). The run seed deals each stop's offers: that many distinct options drawn by weight, in integer thousandths, without replacement, from the SHA-256 stream of the seed, the stop's index and the journey's own stage name (IslandSeeds), so the deal depends on nothing else, every peer deals the same with nothing sent and no island's generation moves. The first offer is the stop's default. Run seed 0 deals the main line first, then the pool in order. A stop offered more than one island is a fork. With no stops (or not one per island) every stop holds its main line alone.

el-reparto: a chain that two stops' pools hold SHALL be offered at one of them at most in a run. The stops are dealt in order from the first, and a stop's deal leaves out every chain an earlier stop's deal offered, unless that chain is the stop's own main line. A stop left with fewer options than it offers offers what it has. The deal still depends on the seed and the index alone, so a choice at one fork never changes what a later fork offers. Run seed 0 leaves out the same chains from the pool in order.

#### Scenario: Solo reads the journey
- **GIVEN** a 1-player run, offline
- **WHEN** the journey is asked about island 3
- **THEN** its main line is `reef_traps` at mile 20, stage 1, in the act "Los cayos", and the main line after it is `reef_traps`

#### Scenario: Past the last island
- **GIVEN** the shipped journey of 6 islands
- **WHEN** the journey is asked for the island after island 6
- **THEN** there is none, and the mile past it is 90

#### Scenario: A line has no fork
- **GIVEN** a journey with no stops
- **WHEN** island 4 is asked for its offers for any run seed
- **THEN** it offers its main line alone and is no fork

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

#### Scenario: A shared chain is offered once a run
- **GIVEN** a journey whose stops 2 and 3 both hold `chain_b` beside their main line `chain_a` and other options, each offering 2
- **WHEN** both stops' offers are dealt for run seeds 1 to 500
- **THEN** no seed offers `chain_b` at both stops, `chain_b` is offered at stop 3 only on seeds whose stop 2 did not offer it, and `chain_a` may be offered at both

#### Scenario: The deal ignores the party's choices
- **GIVEN** a run whose island 3 offered `mangrove_maze`, the party having taken `reef_traps` there
- **WHEN** island 4's offers are asked on any peer, before or after the choice
- **THEN** they are the same, and they do not hold `mangrove_maze`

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

### Requirement: The landing
Leaving the journey's last island by a crossing with at least one living rider SHALL be the final crossing: when nobody is left playing on the island, the party has landed at mile 90. On every peer `IslandTravel.landed` becomes true and `journey_landed` is emitted once, and the run is over (the summary shows, as when a run ends any other way). A run that ends with nobody alive, or by a capture's release from the last island, is not a landing. With exactly 1 player the landing needs only that player's crossing to end with them alive.

#### Scenario: Solo lands
- **GIVEN** a 1-player run, offline, on island 6
- **WHEN** the player's raft crossing ends with them alive
- **THEN** `landed` is true, `journey_landed` was emitted once, the islands reached are 6 and the run is over

#### Scenario: A whole solo run
- **GIVEN** a 1-player run, offline, with run seed 1
- **WHEN** the player crosses from each island in turn, mending or rebuilding the raft when it is refused or lost
- **THEN** they stand on islands 1 to 6 in order, islands 3 to 6 are the generated reefs of run seed 1 at those indexes, and the sixth crossing lands them

#### Scenario: Dying on the last island
- **GIVEN** a 1-player run on island 6
- **WHEN** the player dies there
- **THEN** the run is over, `landed` is false and `journey_landed` is never emitted

#### Scenario: One of two lands
- **GIVEN** a 2-player run on island 6
- **WHEN** one rider's crossing ends alive and the other player then dies on the island
- **THEN** the party has landed, on both peers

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
An island with a fork ahead SHALL have the arrow post: a driftwood arrow nailed to a post on the free dry cell nearest the raft site at least 3 cells from it (the solo spawn, then the landing, on an island with no site), at least 2 cells from every cell the raft is drawn over and with no water on its four sides (where no free cell is both, one clear of the raft comes before one away from the water, and where none is clear of her it is the nearest at least 3 cells from the site), from the cells a player can walk to from the landing, ties to the upper and then the left cell, so every peer puts it on the same cell with nothing sent; no NPC stands on that cell, and nothing comes to rest on it: a pick-up that would, laid by the island, dropped, thrown or dug up, SHALL lie on the nearest free dry cell beside it; a buried cache, a heavy find or the shore's rite point drawn on it SHALL lie on the nearest other cell where it may; and no piece of the soaked manual lies on it or beside it, so interact at the post is always the post's. Holding interact at it for 0.6 s turns the heading. Its prompt is "Cambiar el rumbo" with the heading now ("[E] Cambiar el rumbo (ahora: El cayo del arrecife)"), and its board points left for the first offer and right for the second, alternating. While the heading holds it cannot be used. An island with no fork ahead has no post, unless the needle can be followed from it (secret-cay "Seguir la aguja"). Three seconds after the party lands on an island with a fork ahead, each peer's notice row names the islands offered; at the first fork of a run (one taken up again on another day may say it once more) it says what the arrow is for as well, to whoever has crossed in fewer than 2 runs before this one (their own profile's log); a turn is told on every peer ("<name> cambió el rumbo: …", "Rumbo: …" to the player who turned it), and once the heading holds, a player still ashore reads where the party went. Drawing and words are client-side and change nothing. With exactly 1 player the post and its words are the same.

#### Scenario: Solo finds the post
- **GIVEN** a 1-player run, offline, landing on an island with a fork ahead
- **WHEN** the island loads
- **THEN** the post stands at least 3 cells from the raft site on a dry cell the player can walk to, its prompt names the first offer, and the notice row names both offers and, on their first runs, the arrow

#### Scenario: No fork, no post
- **GIVEN** an island whose next stop offers one island
- **WHEN** it loads
- **THEN** it has no arrow post

#### Scenario: Solo, a find at the foot of the post
- **GIVEN** a 1-player run, offline, on an island with a fork ahead
- **WHEN** a coconut is laid on the post's cell, or the player drops one there
- **THEN** it lies on a cell beside the post, and interact at the post turns the heading

#### Scenario: Solo, the second fork
- **GIVEN** a 1-player run, offline, whose player read the whole lesson at the first fork
- **WHEN** they land on the next island with a fork ahead
- **THEN** the notice row names both offers and says nothing about the arrow

#### Scenario: Solo, somebody who knows the way
- **GIVEN** a 1-player run, offline, whose player's profile holds 2 runs that crossed
- **WHEN** they land on the first island with a fork ahead
- **THEN** the notice row names both offers and says nothing about the arrow

#### Scenario: Solo, aboard the raft
- **GIVEN** a 1-player run, offline, on an island with a fork ahead and a raft ready to sail
- **WHEN** the player stands on any cell the raft is drawn over
- **THEN** interact is never the post's, the post is not drawn on her deck, and at the post's foot it turns the heading as before

#### Scenario: Solo, a boat by the post
- **GIVEN** a 1-player run, offline, on a reef where the fishing boat waits in the water nearest the raft, with a fork ahead
- **WHEN** the player stands on the beach in front of the boat
- **THEN** interact there hails the boat, and nothing fixed on the island is on the post's cell

### Requirement: The shipped forks
The shipped journey (`journey.tres`) SHALL give every island a stop: islands 1, 2 and 6 hold their main line alone (the sandbar, the coast cay, the final bar), and islands 3, 4 and 5 are forks on every run ("The island 3 fork", "The rocky key at island 4", "The storm key at island 5"). A fork island's mile, stage and act are the same whichever island is taken. No chain but the main line, `reef_traps`, is offered at two stops of one run. With exactly 1 player, offline, the lone player's heading picks each fork.

#### Scenario: Island 4 is a fork
- **GIVEN** the shipped journey
- **WHEN** island 4's offers are dealt for run seeds 1 to 300
- **THEN** every deal offers two different islands, and seed 0 deals `reef_traps` first

#### Scenario: Every run's forks
- **GIVEN** the shipped journey
- **WHEN** every stop's offers are dealt for run seeds 1 to 300
- **THEN** islands 1, 2 and 6 offer their main line alone, islands 3, 4 and 5 offer two different islands each, and no chain other than `reef_traps` is offered at two stops of the same seed

#### Scenario: Solo sails to the lighthouse
- **GIVEN** a 1-player run, offline, landed on island 3, where island 4's post offers `lighthouse_caridad`
- **WHEN** the player turns the post to `lighthouse_caridad` and the crossing ends
- **THEN** the party lands on island 4 `lighthouse_caridad` at mile 35, stage 2

### Requirement: The island 3 fork
The shipped journey's island 3 stop SHALL hold `reef_traps` (weight 1), `mangrove_maze` (weight 1) and `rock_colony` (weight 0.25) and offer two of them, dealt by the run seed, so island 3 is a fork on every run. Island 3's mile (20), stage and act are the same whichever is taken; the second act opens there under the name "Los cayos" ("The cays"). Run seed 0 deals `reef_traps` and `mangrove_maze`. A run offered the mangrove or the rocky key at island 3 is not offered it again at island 4. With exactly 1 player, offline, the lone player's heading picks it.

#### Scenario: Island 3 is a fork
- **GIVEN** the shipped journey
- **WHEN** island 3's offers are dealt for run seeds 1 to 2,000
- **THEN** every deal offers two different chains of the three, `mangrove_maze` is offered on at least 1,600 seeds, `rock_colony` on 400 to 800 seeds, and seed 0 deals `reef_traps` then `mangrove_maze`

#### Scenario: Solo sails into the mangrove
- **GIVEN** a 1-player run, offline, landed on the coast cay
- **WHEN** the player turns the post to `mangrove_maze` and the crossing ends
- **THEN** the party lands on island 3 `mangrove_maze` at mile 20, where the second act "Los cayos" opens

#### Scenario: Solo sails to the rocky key at island 3
- **GIVEN** a 1-player run, offline, landed on the coast cay, where island 3's post offers `rock_colony`
- **WHEN** the player turns the post to `rock_colony` and the crossing ends
- **THEN** the party lands on island 3 `rock_colony` at mile 20, and island 4's post does not offer `rock_colony`

### Requirement: The rocky key at island 4
The shipped journey's island 4 stop SHALL hold `reef_traps`, `lighthouse_caridad`, `rock_colony` and `mangrove_maze` (weight 1 each) and offer two of them, dealt by the run seed, leaving out any of them island 3's deal offered other than `reef_traps`, so island 4 is a fork on every run. Run seed 0 deals `reef_traps` and `lighthouse_caridad`. Island 4's mile, stage and act are the same whichever is taken. With exactly 1 player, offline, the lone player's heading picks it.

#### Scenario: Island 4 deals two of three
- **GIVEN** the shipped journey
- **WHEN** island 4's offers are dealt for run seeds 1 to 2,000
- **THEN** every deal offers two different chains of the three (or two) its pool has left once island 3's are left out, none that island 3's deal of the same seed offered other than `reef_traps`; `rock_colony` is offered on 800 to 1,200 seeds, `mangrove_maze` on 100 to 400 seeds and `lighthouse_caridad` on at least 1,300 seeds; and seed 0 deals `reef_traps` and `lighthouse_caridad`

#### Scenario: Solo sails to the rocky key
- **GIVEN** a 1-player run, offline, on island 3, where island 4's post offers `rock_colony`
- **WHEN** the player turns the post to `rock_colony` and the crossing ends
- **THEN** the party lands on island 4 `rock_colony`

#### Scenario: Solo sails to the mangrove at island 4
- **GIVEN** a 1-player run, offline, on the reef at island 3, where island 4's post offers `mangrove_maze`
- **WHEN** the player turns the post to `mangrove_maze` and the crossing ends
- **THEN** the party lands on island 4 `mangrove_maze` at mile 35, stage 2, and Ramón does not stand on it

### Requirement: The final approach at island 6
The shipped journey's island 6 SHALL be the final approach, `final_sandbar`, on every run: its stop offers only `final_sandbar`, it is the journey's last island and its mile is 70; island 5's mile is 52, so the last leg (20 miles) stays the journey's longest. Leaving it is the run's final crossing. Islands 3 to 5 keep their pools. With exactly 1 player, offline, the lone player's run ends on it the same way.

#### Scenario: Every run's sixth island is the final bar
- **GIVEN** the shipped journey
- **WHEN** island 6's offers are dealt for run seeds 0 to 300
- **THEN** each deal offers `final_sandbar` alone, `Journey.is_last(6)` is true, `Journey.mile_at(6)` is 70 and `Journey.mile_at(5)` is 52

#### Scenario: Solo reaches the final bar
- **GIVEN** a 1-player run, offline, on island 5
- **WHEN** the raft leaves island 5 and the crossing ends
- **THEN** the party lands on island 6, `final_sandbar_6`, and leaving it is the final crossing

### Requirement: The storm key at island 5
The shipped journey's island 5 SHALL hold the reef (`reef_traps`) and the storm key (`storm_family`) in its pool, equal weights, two offered: with only these two in the pool both are offered at every seed, and a chain added to the pool later joins the same deal (two of the pool offered). The party picks at the arrow post on island 4, and run seed 0 (fixtures) keeps the reef first. The tiger stays the reef's boss; the storm key's boss is the hurricane. Island 6 stays the final bar. With exactly 1 player, offline, the lone player turns the post and lands on either.

#### Scenario: Island 5 deals the storm key
- **GIVEN** the shipped journey
- **WHEN** island 5's offers are dealt for run seeds 0 to 300
- **THEN** its pool holds the reef and the storm key; the storm key is offered in at least half of the deals and first in at least a quarter of them (with only the two in the pool: in every deal, first in about half); and seed 0 deals the reef first

#### Scenario: Solo turns the post to the storm key
- **GIVEN** a 1-player run, offline, on island 4
- **WHEN** the lone player turns the post to the storm key and the raft crosses
- **THEN** the party lands on island 5, `storm_family_5`, and the hurricane is warned

### Requirement: The island 5 fork
The shipped journey's island 5 stop SHALL hold `reef_traps`, `storm_family` (`el-ciclon`) and `wreck_freighter`, weight 1 each, and offer two, so the run seed deals two of the three, as island 4 deals two of its three since `la-piedra`. Island 5's mile (52), stage and act are the same whichever is taken. Run seed 0 deals the pool as drawn, `reef_traps` then `storm_family`. The shipwreck reef is in island 5's pool only. While Yunior is with the party, the drowned man of the shipwreck reef has his uncle's watch, or it lies beside the blue raft where the yachts take the freighter's place, unless the run has given it out already; on another reef it lies beside the empty raft, on the storm key at the wreck field (island-generation "Storm key contents"), and on the last cay by its wrack. With exactly 1 player, offline, the lone player's heading picks it.

#### Scenario: Island 5 deals two of three
- **GIVEN** the shipped journey
- **WHEN** island 5's offers are dealt for run seeds 1 to 300
- **THEN** every deal offers two chains, `wreck_freighter` is offered at least 150 times and comes first at least 70 times, seed 0 deals `reef_traps` and `storm_family`, and no other stop holds `wreck_freighter`

#### Scenario: Solo sails to the wreck
- **GIVEN** a 1-player run, offline, landed on island 4, on a seed that deals the shipwreck reef
- **WHEN** the player turns the post to `wreck_freighter` and the crossing ends
- **THEN** the party lands on island 5 `wreck_freighter` at mile 52

### Requirement: Island names inside a sentence
The lines that name islands inside a sentence (the fork's, the lookout's and the one that the heading is held) SHALL write a name that begins with an article with a small letter, in Spanish and in English, and SHALL say "pa'l" for "pa' el". A name alone after a label keeps its capital. It is the same for exactly 1 player.

#### Scenario: Solo at a fork
- **GIVEN** a 1-player run with the reef cay and the lighthouse cay ahead
- **WHEN** the fork is told
- **THEN** the line reads "el cayo del arrecife o el cayo del faro" in Spanish and "the reef cay or the lighthouse cay" in English

### Requirement: Another face at the fork
After the line that names the islands a fork offers, a peer's notice row SHALL show a page that names each of them that this install's player has stood on in an earlier run and that still has a variant they have never seen, in this run either ("En el cayo del faro hay veces que encuentras otra cosa, y no la has visto."); no page when there is none. On landing it SHALL name each island once a run (one taken up again on another day may say it once more): a later fork that offers the same one says nothing more of it. It SHALL show again, for that island alone, after the line of the reader's own turn of the arrow, and not after another player's. Whoever has left the island or was taken off it SHALL read no more of it. It SHALL say nothing of what this run rolled, and never name the secret cay. Each peer reads its own profile and nothing is sent. The same with exactly 1 player, offline.

#### Scenario: Solo, the dark lighthouse
- **GIVEN** exactly one player offline who has been at the lighthouse and never at the dark one
- **WHEN** they land before a fork that offers the lighthouse and the rocky cay
- **THEN** after the two names the row reads "En el cayo del faro hay veces que encuentras otra cosa, y no la has visto."

#### Scenario: Solo, turning the arrow
- **GIVEN** the same player, with the arrow on the rocky cay, of which they have seen both faces
- **WHEN** they turn it to the lighthouse, and then back
- **THEN** the page about the lighthouse follows "Rumbo: El cayo del faro.", and nothing follows the other turn

#### Scenario: A first run
- **GIVEN** a player who has stood on neither cay
- **WHEN** they land before the fork
- **THEN** the row says only the two names and where the arrow is

#### Scenario: Solo, the same cay at the next fork
- **GIVEN** exactly one player offline who read at one fork that the lighthouse has another face, and went elsewhere
- **WHEN** they land before the next fork, which offers the lighthouse again
- **THEN** the row says the names and nothing about its faces

### Requirement: Who is told that the heading is set
When the first of a party leaves an island with a fork ahead, or with the needle's two pieces, whoever is still ashore (or watches from there) SHALL read where they went and that the heading does not change any more, in words that speak of somebody else: by name when exactly one has left ("Yuni ya salió pa'l cayo de la costa. El rumbo no se cambia.", or "Yuni ya salió siguiendo la aguja. El rumbo no se cambia."), and "Ya hay quien salió pa'l cayo de la costa. El rumbo no se cambia." when more have. Who left SHALL read nothing of it. A lone player never does.

#### Scenario: One leaves, one stays
- **GIVEN** a host and a guest on an island with a fork ahead, its heading on the coast cay
- **WHEN** the host sets off without the guest
- **THEN** the guest reads the host's name and "ya salió pa'l cayo de la costa. El rumbo no se cambia." and the host does not

#### Scenario: Two leave, one stays
- **GIVEN** three friends on an island with a fork ahead, its heading on the coast cay
- **WHEN** two of them set off together
- **THEN** the third reads "Ya hay quien salió pa'l cayo de la costa. El rumbo no se cambia."

#### Scenario: Solo
- **GIVEN** exactly one offline player on an island with a fork ahead
- **WHEN** they set off
- **THEN** nothing is said of a heading that cannot change

### Requirement: The fork is told to whoever joins
A player who joins or comes back on an island with a fork ahead SHALL read the line that names the islands it offers, as whoever lands there does ("The arrow post"), a few seconds after their HUD comes up, while the heading can still be turned. Once a crossing has left the island, and the heading holds, a newcomer reads nothing of it: there is no arrow to turn. Each peer reads it off its own island and nothing is sent. Solo: nobody joins, and whoever plays alone reads the line on landing and only then.

#### Scenario: Joining with the fork ahead
- **GIVEN** a host on an island with a fork ahead that nobody has left
- **WHEN** a friend joins
- **THEN** the friend reads that the way splits and which islands it offers

#### Scenario: Joining when the heading holds
- **GIVEN** the same island after a crossing has left it
- **WHEN** a friend joins
- **THEN** the friend's row says nothing of the fork

#### Scenario: Solo
- **GIVEN** exactly one offline player on the first island, which has no fork ahead
- **WHEN** their run begins
- **THEN** nothing is said of a fork
