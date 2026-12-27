## ADDED Requirements

### Requirement: What a page gives way to
The answer to what a player just did SHALL go over a page of the notice row that is on show, and the rest of the pages after it. News that waits behind such an answer SHALL be read before the next page, as news on show is. What no longer holds SHALL be dropped: the fork's pages (what is ahead, and what is still to be seen beyond it) when the heading is turned or held, and every page once the player is away from the island. Each player's own screen, the same with exactly 1 player, offline.

#### Scenario: Solo, a rope tied in the middle of a hint
- **GIVEN** one offline player whose row shows the first page of a hint
- **WHEN** they put a rope into the raft
- **THEN** the row says what went in, and then the hint's next page

#### Scenario: News behind a refusal
- **GIVEN** a player who was just refused something, with news waiting behind the refusal and a hint still to be said
- **WHEN** the refusal goes
- **THEN** the news is read, and then the hint

#### Scenario: Solo, under way before the fork is said
- **GIVEN** one offline player with the fork's line still waiting
- **WHEN** they push the raft off
- **THEN** the line is not said at sea

## MODIFIED Requirements

### Requirement: Pages wait their turn
What takes one or more pages to say on the notice row (a found route's hint, the fork ahead, what a lookout shows) SHALL be shown at least 6 s a page, and as long as the row's own reading time when that is longer, in the order it was said, each once the row has no alert on it. No page's time SHALL run while the screen is covered. An alert SHALL still go over a page at once; a page covered so before it was on show for 3 s SHALL be shown again, once. The same with exactly 1 player, offline.

#### Scenario: Solo, a way off in sight and a fork ahead
- **GIVEN** one offline player landing on an island with a stranded almendrón in sight and a fork ahead
- **WHEN** the picture comes
- **THEN** they read all of the almendrón's hint, and then all of the fork's line

#### Scenario: Solo, crabs in the middle of a hint
- **GIVEN** one offline player whose row has shown a hint for a second
- **WHEN** the crabs come
- **THEN** the row says so at once, and says the hint again after it, once

#### Scenario: Solo, a long hint
- **GIVEN** one offline player who finds the mangrove's skiff, whose second page takes longer than 6 s to read
- **WHEN** the row shows it
- **THEN** it stays as long as the row's own count says it takes to read
