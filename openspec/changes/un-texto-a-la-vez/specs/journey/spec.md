## MODIFIED Requirements

### Requirement: The arrow post
An island with a fork ahead SHALL have the arrow post: a driftwood arrow nailed to a post on the free dry cell nearest the raft site at least 3 cells from it (the solo spawn, then the landing, on an island with no site), at least 2 cells from every cell the raft is drawn over and with no water on its four sides (where no free cell is both, one clear of the raft comes before one away from the water, and where none is clear of her it is the nearest at least 3 cells from the site), from the cells a player can walk to from the landing, ties to the upper and then the left cell, so every peer puts it on the same cell with nothing sent; no NPC stands on that cell, and nothing comes to rest on it: a pick-up that would, laid by the island, dropped, thrown or dug up, SHALL lie on the nearest free dry cell beside it; a buried cache, a heavy find or the shore's rite point drawn on it SHALL lie on the nearest other cell where it may; and no piece of the soaked manual lies on it or beside it, so interact at the post is always the post's. Holding interact at it for 0.6 s turns the heading. Its prompt is "Cambiar el rumbo" with the heading now ("[E] Cambiar el rumbo (ahora: El cayo del arrecife)"), and its board points left for the first offer and right for the second, alternating. While the heading holds it cannot be used. An island with no fork ahead has no post. Three seconds after the party lands on an island with a fork ahead, each peer's notice row names the islands offered; at the first fork of a run (one taken up again on another day may say it once more) it says what the arrow is for as well, to whoever has crossed in fewer than 2 runs before this one (their own profile's log); a turn is told on every peer ("<name> cambió el rumbo: …", "Rumbo: …" to the player who turned it), and once the heading holds, a player still ashore reads where the party went. Drawing and words are client-side and change nothing. With exactly 1 player the post and its words are the same.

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
