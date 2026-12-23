## MODIFIED Requirements

### Requirement: The soaked manual
On one island of each run, picked from the run seed among the islands `island_min` to `island_max` (2 to 5) and never an off-graph layout, the island SHALL hold a soaked manual: a stand on a dry land cell 4 to 14 steps of walking from the first landing cell, and `pages` (3) loose pages on dry land cells at least 10 steps from the landing and 8 tiles from the page or stand picked before, every cell reachable on foot and clear of everything that stands on the island. The cells are picked after the island is built, from its rows and its place in the journey, so every peer lays them the same and the generator is untouched; an island with room for fewer than `pages_min` (2) pages holds none. On the host, a completed hold on a page (1 s) finds it for the whole party; while pages are missing the stand's prompt counts them ("Mirar el manual (1/3)") and a press tells the player who made it, and nobody else, what the thing is and how many pages it lacks; every page found is said on every player's own screen with how many are left, and the last one says where the covers are; with every page found, a completed hold on the stand (3 s, "Armar el manual (3/3)") puts it together once and applies the data's reward, TEACH_RECIPE to the solver's party through the taught-recipe path. Every client sees pages found and the manual done, and a joiner finds them as they stand. With exactly 1 player offline that player finds every page and learns the recipe alone, and nothing is sent.

#### Scenario: One island a run
- **GIVEN** run seed 7
- **WHEN** the manual is furnished for islands 1 to 6 of the coast cay's layout, and for the secret cay
- **THEN** exactly one island gets it, the one `island_for` names, and the secret cay never does

#### Scenario: Where it lies
- **GIVEN** the coast cay and a seed
- **WHEN** the spots are picked twice
- **THEN** both picks are the same 4 cells of dry land, the stand 4 to 14 steps from the landing, each page 10 steps or more from it and 8 tiles from the one before, none on a pick-up

#### Scenario: Solved alone
- **GIVEN** 1 player, offline, on the manual's island
- **WHEN** they hold on the stand, then on each page, then on the stand again
- **THEN** the first press says that three pages are missing and the prompt reads "el manual (0/3)"; each page is found; the last hold puts it together, the player knows `raft_amarre` for the run, the stand cannot be used again and nothing was sent

#### Scenario: Solved by a party
- **GIVEN** a host, a client and a later joiner
- **WHEN** the client's player finds one page and the host's the rest, and the client's player puts it together
- **THEN** every player knows the recipe on the host, the client's own list has it, and every peer shows the manual done

#### Scenario: A client cannot say it found a page
- **GIVEN** a host and a client
- **WHEN** the client's copy of a page reports a hold
- **THEN** the page is found on neither peer
