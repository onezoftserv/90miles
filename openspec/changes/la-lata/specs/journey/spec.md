## ADDED Requirements

### Requirement: The road to the tin
While something left on an earlier trip waits in the host's tin (`endings-progression`, "The tin") and the fork ahead offers its kind of island for island 3 or 4, every peer on the island SHALL be told once: a page of its own on the notice row, after the fork's line and its small print, saying on which island it is and that somebody may have got there first; the host's names the thing too, so the road can be weighed against its small print, and the others' say whose it is and not what. A joiner reads it with the rest of the fork's pages. The arrow, a vote and the crossing treat that heading like any other. A fork that does not offer it says nothing, and neither do the needle and the secret cay. With exactly 1 player, offline, the same.

#### Scenario: Solo, the page
- **GIVEN** one offline player with a flare waiting on the reef, landing on island 2 of a normal run whose fork offers the mangrove and the reef
- **WHEN** the fork's line and its small print have had their time
- **THEN** the row says "Lo que te espera en la lata 'tá en el cayo del arrecife: Bengala. Si nadie llegó primero."

#### Scenario: Solo, the other fork
- **GIVEN** the same player at a fork that offers the lighthouse and the rocky key
- **WHEN** they land
- **THEN** no page says anything of a tin and nothing hangs from the board

#### Scenario: Solo, once it has been opened
- **GIVEN** the same player, who opened the tin on island 3
- **WHEN** island 3's fork offers a reef again
- **THEN** no page says anything of a tin

## MODIFIED Requirements

### Requirement: The arrow post
An island with a fork ahead SHALL have the arrow post: a driftwood arrow nailed to a post on the free dry cell nearest the raft site at least 3 cells from it (the solo spawn, then the landing, on an island with no site), at least 2 cells from every cell the raft is drawn over and with no water on its four sides (where no free cell is both, one clear of the raft comes before one away from the water, and where none is clear of her it is the nearest at least 3 cells from the site), from the cells a player can walk to from the landing, ties to the upper and then the left cell, so every peer puts it on the same cell with nothing sent; no NPC stands on that cell, and nothing comes to rest on it: a pick-up that would, laid by the island, dropped, thrown or dug up, SHALL lie on the nearest free dry cell beside it; a buried cache, a heavy find or the shore's rite point drawn on it SHALL lie on the nearest other cell where it may; and no piece of the soaked manual lies on it or beside it, so interact at the post is always the post's. Holding interact at it for 0.6 s turns the heading, or calls a vote where one is due ("A show of hands at the arrow"). Its prompt is "Cambiar el rumbo", or "Pedir votación" where a hold calls one, with the heading now ("[E] Cambiar el rumbo (ahora: El cayo del arrecife)"), and its print after a comma where the fork has one ("The small print of a heading"), and its board points left for the first offer and right for the second, alternating. A post whose fork has small print SHALL have a sheet of paper nailed under the board, and while the heading now leads to an island 3 or 4 of the kind where the party's tin waits, a small tin SHALL hang from the board's tail end, never from its tip ("The road to the tin"). While the heading holds it cannot be used. An island with no fork ahead has no post, unless the needle can be followed from it (secret-cay "Seguir la aguja"). Three seconds after the party lands on an island with a fork ahead, each peer's notice row names the islands offered; at the first fork of a run (one taken up again on another day may say it once more) it says what the arrow is for as well, to whoever has crossed in fewer than 2 runs before this one (their own profile's log); a turn is told on every peer ("<name> cambió el rumbo: …", "Rumbo: …" to the player who turned it, and to everybody when a vote decides it), and once the heading holds, a player still ashore reads where the party went. Drawing and words are client-side and change nothing. With exactly 1 player the post and its words are the same.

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

#### Scenario: Solo, a tin on the board
- **GIVEN** one offline player with something waiting on the lighthouse's kind, at a fork that offers it first and the reef second
- **WHEN** they look at the post, turn it, and turn it again
- **THEN** a tin hangs from the board, then none, then the tin again, and the prompt says nothing of it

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
