## ADDED Requirements

### Requirement: A show of hands at the arrow
While El amarillo stands on the island ("The man at the arrow" of `npcs-dialogue`), no crossing has left it, the needle is not one of the ways and two or more players can vote, a hold at the arrow post SHALL not turn the arrow: it SHALL open a vote between the fork's two headings, with that player's hand up for the one the arrow does not show. Every living player on the island who is awake can vote, wherever they stand and whatever happens to them (at the dominoes table too); the dead, whoever sleeps and whoever has left cannot. Each has one hand, and SHALL be able to raise it, or move it to the other heading, until the vote closes; a hold at the post while a vote is open raises that player's hand for the heading the arrow does not show.

It SHALL close when the hands still down could not change what it decides, or after 15 s (data) of the host's own clock, which neither sleep nor somebody else's pause makes shorter. The heading with more hands wins; whoever raised none does not count. On a tie the heading with more hands of the players who lost the last vote that somebody lost on an earlier island wins; and if that is even too, or nobody has lost one there, the arrow stays as it was. So every tie on one island ends the same way. A player loses a vote when their hand was up for the heading that was not decided. The arrow SHALL move only then, once, to what was decided.

A vote SHALL end as if nobody had called it, with the arrow as it was, if a crossing leaves the island, another island loads, the arrow's choices change, no hand is left up or fewer than two players can vote.

Each player SHALL be able to call one vote on each island; one that ended as if nobody had called it does not count. A hold by whoever has called theirs opens none and does not move the arrow, and El amarillo tells that player why. With exactly 1 player, or with only one who can vote, there is no vote: a hold turns the arrow at once, as where he is not.

#### Scenario: Solo, an assembly of one
- **GIVEN** one offline player on island 2 beside El amarillo
- **WHEN** they hold at the arrow post
- **THEN** the arrow turns at once, no card shows, and he says "Un voto a favor. Uno en contra, de la misma persona, pero con disciplina."

#### Scenario: Three against one
- **GIVEN** a party of four on island 3, the arrow on the lighthouse
- **WHEN** one holds at the post and the other three raise their hands for the lighthouse, one of them from the far end of the island
- **THEN** the vote closes with the last of the three, the arrow never moved, and he says "A favor, tres. En contra, uno. Se aprueba por unanimidad."

#### Scenario: Nobody waits for the one at the crabs
- **GIVEN** a party of four, one of whom is fighting, and a vote called for the reef
- **WHEN** two more raise their hands for the reef
- **THEN** it closes there, with three hands, and the arrow turns to the reef

#### Scenario: Two friends take turns
- **GIVEN** a party of two that has not voted yet, the arrow on the lighthouse
- **WHEN** one calls a vote for the reef and the other raises a hand for the lighthouse, and on the next island the same two disagree again
- **THEN** the first time the arrow stays on the lighthouse, and on the next island it goes where the one who lost wants

#### Scenario: Asking again changes nothing
- **GIVEN** a party of four split two and two on its first vote, the arrow on the lighthouse
- **WHEN** the vote ends, and the other player who wanted the reef calls one and the four raise the same hands
- **THEN** both end with the arrow on the lighthouse

#### Scenario: Nobody looks up
- **GIVEN** a party of three, all awake
- **WHEN** one calls a vote, nobody else raises a hand and 15 s of the host's clock pass
- **THEN** the arrow turns to the caller's heading, with one hand up

#### Scenario: One awake, one asleep
- **GIVEN** a party of two, one of them asleep
- **WHEN** the other holds at the post
- **THEN** the arrow turns at once and nobody is woken

#### Scenario: Gone in the middle
- **GIVEN** a vote open with one hand of three up for the other heading
- **WHEN** another player launches the raft
- **THEN** the raft goes where the arrow pointed, the card closes, he says "Se fueron en plena votación. Eso también se cuenta como voto.", and nobody has lost anything

#### Scenario: Already in the minutes
- **GIVEN** a player whose vote on this island has closed
- **WHEN** they hold at the post again
- **THEN** no vote opens, the arrow does not move, and that player reads "Su moción ya consta en acta. Que la presente otra persona."

#### Scenario: The needle
- **GIVEN** a party of two that carries both secret pieces to an island with a fork and El amarillo
- **WHEN** one holds at the post
- **THEN** the arrow turns at once, as where he is not

## MODIFIED Requirements

### Requirement: The heading at a fork
The party SHALL have one heading at each fork, the host's, which every peer keeps: the island every crossing that leaves the island before the fork goes to, by any route, because a session runs one live island. Unchosen it is the stop's first offer; a heading the run is not offered there counts as unchosen. Any player turns it, on the host, to the fork's next offer in the order they were dealt (wrapping), and every peer hears the new heading at once with the player who turned it; where a vote decides it ("A show of hands at the arrow"), it goes to the heading that won, and the end of the vote tells it by nobody's name. The first crossing that leaves the island (any route) holds the heading until the next island loads; a turn while it holds is refused. A player who joins or rejoins hears the headings and whether this island's holds with the world state; an island id a stop cannot hold is dropped. The heading never changes what a stop offers, the miles, the stages or the acts. With exactly 1 player, offline, the lone player turns it under the same rule.

#### Scenario: Solo turns and sails
- **GIVEN** a 1-player run, offline, on an island with a fork ahead offering A then B
- **WHEN** the player turns the heading once and then launches the raft
- **THEN** the heading is B, it holds once the crossing leaves, a second turn is refused, and B loads as the next island

#### Scenario: A client turns the heading
- **GIVEN** a 2-player run on an island with a fork ahead where El amarillo is not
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
An island with a fork ahead SHALL have the arrow post: a driftwood arrow nailed to a post on the free dry cell nearest the raft site at least 3 cells from it (the solo spawn, then the landing, on an island with no site), at least 2 cells from every cell the raft is drawn over and with no water on its four sides (where no free cell is both, one clear of the raft comes before one away from the water, and where none is clear of her it is the nearest at least 3 cells from the site), from the cells a player can walk to from the landing, ties to the upper and then the left cell, so every peer puts it on the same cell with nothing sent; no NPC stands on that cell, and nothing comes to rest on it: a pick-up that would, laid by the island, dropped, thrown or dug up, SHALL lie on the nearest free dry cell beside it; a buried cache, a heavy find or the shore's rite point drawn on it SHALL lie on the nearest other cell where it may; and no piece of the soaked manual lies on it or beside it, so interact at the post is always the post's. Holding interact at it for 0.6 s turns the heading, or calls a vote where one is due ("A show of hands at the arrow"). Its prompt is "Cambiar el rumbo", or "Pedir votación" where a hold calls one, with the heading now ("[E] Cambiar el rumbo (ahora: El cayo del arrecife)"), and its print after a comma where the fork has one ("The small print of a heading"), and its board points left for the first offer and right for the second, alternating. A post whose fork has small print SHALL have a sheet of paper nailed under the board. While the heading holds it cannot be used. An island with no fork ahead has no post, unless the needle can be followed from it (secret-cay "Seguir la aguja"). Three seconds after the party lands on an island with a fork ahead, each peer's notice row names the islands offered; at the first fork of a run (one taken up again on another day may say it once more) it says what the arrow is for as well, to whoever has crossed in fewer than 2 runs before this one (their own profile's log); a turn is told on every peer ("<name> cambió el rumbo: …", "Rumbo: …" to the player who turned it, and to everybody when a vote decides it), and once the heading holds, a player still ashore reads where the party went. Drawing and words are client-side and change nothing. With exactly 1 player the post and its words are the same.

#### Scenario: Solo finds the post
- **GIVEN** a 1-player run, offline, landing on an island with a fork ahead
- **WHEN** the island loads
- **THEN** the post stands at least 3 cells from the raft site on a dry cell the player can walk to, its prompt names the first offer, and the notice row names both offers and, on their first runs, the arrow

#### Scenario: No fork, no post
- **GIVEN** an island whose next stop offers one island
- **WHEN** it loads
- **THEN** it has no arrow post

#### Scenario: Solo, a post with a paper
- **GIVEN** one offline player on an island whose fork has small print
- **WHEN** they look at the post
- **THEN** it has the sheet nailed under the board, and on an island whose fork has none it has not

#### Scenario: Two at the post
- **GIVEN** a party of two on an island where El amarillo stands
- **WHEN** one of them looks at the post
- **THEN** its prompt says "[E] Pedir votación (ahora: …)", and on an island where he does not stand "[E] Cambiar el rumbo (ahora: …)"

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
