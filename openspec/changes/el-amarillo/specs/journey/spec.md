## ADDED Requirements

### Requirement: The small print of a heading
In one run of two (data), by the run's number alone and never at number 0, the forks SHALL have a small print. In those runs each of the two islands offered at the forks of islands 2, 3 and 4 SHALL carry one of six: `veril`, `bajo`, `lancha`, `crucero`, `vecina`, `novedad`. Which SHALL come from the run's number, the stop and the offer alone, by the highest of one roll each, so everybody who plays that number reads the same and nothing is sent; the two of one fork are never alike. Leaving island 2, where the cutter already keeps watch and a neighbour may be due, only `bajo`, `crucero` and `novedad` SHALL be dealt. The secret cay, the needle and a stop with one offer have none.

A print SHALL hold for every crossing that leaves that island for that island on a raft, a boat or the car, whatever its seats and its fittings; a swim, the pod, a board and the turtle have none. What each does at sea is "The price of a heading" (`crossing`). It stays the same after a capture, a restart of an island and a run put down.

Nobody SHALL pay one unread. On every peer whose player is on the island, the notice row SHALL show both prints on a page of its own after the fork's line, also to whoever joins or comes back while the fork is ahead; the arrow post's prompt SHALL have the print of the heading now; a turn SHALL be told with the print of the new one, for 6 s, and the pages not read yet SHALL go on after it; and as a crossing with a print opens, its riders' row SHALL say once where it goes and by which print. A player who has left the island SHALL read none of its pages at sea. The words are in `lines.md`. With exactly 1 player, offline, the same.

#### Scenario: Solo, one run of two
- **GIVEN** 20,000 run numbers
- **WHEN** each is asked
- **THEN** 49 to 51 of 100 have small print, at all three forks, and number 0 has none; no fork has two alike; in the runs that have it each of the three kinds is on 32 to 35 of 100 headings leaving island 2, and each of the six on 15 to 18 leaving islands 3 and 4

#### Scenario: Solo, landing on island 3
- **GIVEN** one offline player who lands on island 3 of a run whose fork ahead has `crucero` on the lighthouse and `veril` on the reef
- **WHEN** the fork's line has had its time
- **THEN** the row says "Letra chiquita, en balsa o bote: el cayo del faro, detrás del crucero. Más que recoger y más que esquivar. El cayo del arrecife, por el veril. Mucho más corto, dos tiburones más."

#### Scenario: Solo, turning the arrow
- **GIVEN** the same player at the post, the arrow on the lighthouse
- **WHEN** they look at it and hold it
- **THEN** its prompt read "(ahora: El cayo del faro, detrás del crucero. Más que recoger y más que esquivar.)", and the row says "Rumbo: El cayo del arrecife, por el veril. Mucho más corto, dos tiburones más."

#### Scenario: Solo, gone before the page
- **GIVEN** one offline player who launches the raft 4 s after landing, while the fork's line is on the row
- **WHEN** the crossing opens and runs
- **THEN** the row says once the heading they took with its print, and no page of the island is shown at sea

#### Scenario: Solo, after a capture
- **GIVEN** one offline player caught on the crossing out of island 3, who begins island 2 again
- **WHEN** they read its arrow, and the arrow of island 3 when they come back to it
- **THEN** all four prints are the ones they had

#### Scenario: Somebody comes in late
- **GIVEN** a party on island 3 whose fork has small print, two minutes ashore
- **WHEN** a player joins, or comes back after losing the connection
- **THEN** their row shows the fork's line and then both prints, as to somebody who has just landed

## MODIFIED Requirements

### Requirement: The arrow post
An island with a fork ahead SHALL have the arrow post: a driftwood arrow nailed to a post on the free dry cell nearest the raft site at least 3 cells from it (the solo spawn, then the landing, on an island with no site), at least 2 cells from every cell the raft is drawn over and with no water on its four sides (where no free cell is both, one clear of the raft comes before one away from the water, and where none is clear of her it is the nearest at least 3 cells from the site), from the cells a player can walk to from the landing, ties to the upper and then the left cell, so every peer puts it on the same cell with nothing sent; no NPC stands on that cell, and nothing comes to rest on it: a pick-up that would, laid by the island, dropped, thrown or dug up, SHALL lie on the nearest free dry cell beside it; a buried cache, a heavy find or the shore's rite point drawn on it SHALL lie on the nearest other cell where it may; and no piece of the soaked manual lies on it or beside it, so interact at the post is always the post's. Holding interact at it for 0.6 s turns the heading. Its prompt is "Cambiar el rumbo" with the heading now ("[E] Cambiar el rumbo (ahora: El cayo del arrecife)"), and its print after a comma where the fork has one ("The small print of a heading"), and its board points left for the first offer and right for the second, alternating. A post whose fork has small print SHALL have a sheet of paper nailed under the board. While the heading holds it cannot be used. An island with no fork ahead has no post, unless the needle can be followed from it (secret-cay "Seguir la aguja"). Three seconds after the party lands on an island with a fork ahead, each peer's notice row names the islands offered; at the first fork of a run (one taken up again on another day may say it once more) it says what the arrow is for as well, to whoever has crossed in fewer than 2 runs before this one (their own profile's log); a turn is told on every peer ("<name> cambió el rumbo: …", "Rumbo: …" to the player who turned it), and once the heading holds, a player still ashore reads where the party went. Drawing and words are client-side and change nothing. With exactly 1 player the post and its words are the same.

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
