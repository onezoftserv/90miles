## ADDED Requirements

### Requirement: Pages wait their turn
What takes one or more pages to say on the notice row (a found route's hint, the fork ahead and what is still to be seen beyond it, what a lookout shows) SHALL be shown 6 s a page, in the order it was said, each once the row has no alert on it. No page's time SHALL run while the screen is covered. An alert SHALL still go over a page at once; a page covered so before it was on show for 3 s SHALL be shown again, once. The answer to what a player just did SHALL go over what is on show, and the rest after it. What no longer holds SHALL be dropped: the fork's pages when the heading is turned or held, and every page once the player is away from the island. Each player's own screen, the same with exactly 1 player, offline.

#### Scenario: Solo, a way off in sight and a fork ahead
- **GIVEN** one offline player landing on an island with a stranded almendrón in sight and a fork ahead
- **WHEN** the picture comes
- **THEN** they read all of the almendrón's hint, and then all of the fork's line

#### Scenario: Solo, crabs in the middle of a hint
- **GIVEN** one offline player whose row has shown a hint for a second
- **WHEN** the crabs come
- **THEN** the row says so at once, and says the hint again after it, once
