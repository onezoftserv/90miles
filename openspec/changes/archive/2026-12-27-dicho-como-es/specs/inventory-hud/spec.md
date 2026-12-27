## ADDED Requirements

### Requirement: What a page gives way to
The answer to what a player just did SHALL go over a page of the notice row that is on show, and the rest of the pages after it. What no longer holds SHALL be dropped: the fork's pages (what is ahead, and what is still to be seen beyond it) when the heading is turned or held, and every page once the player is away from the island. Each player's own screen, the same with exactly 1 player, offline.

#### Scenario: Solo, a rope tied in the middle of a hint
- **GIVEN** one offline player whose row shows the first page of a hint
- **WHEN** they put a rope into the raft
- **THEN** the row says what went in, and then the hint's next page

#### Scenario: Solo, under way before the fork is said
- **GIVEN** one offline player with the fork's line still waiting
- **WHEN** they push the raft off
- **THEN** the line is not said at sea

### Requirement: News before the next page
News that waits behind a refusal with no page on show SHALL be read before the next page, as news on show is. A page that a refusal covers takes the row's one waiting place, and news is lost then ("The notice row ranks its lines"). The same with exactly 1 player, offline.

#### Scenario: News behind a refusal
- **GIVEN** a solo player, offline, who was just refused something, with news waiting behind the refusal and a hint still to be said
- **WHEN** the refusal goes
- **THEN** the news is read, and then the hint

## MODIFIED Requirements

### Requirement: Pages wait their turn
What takes one or more pages to say on the notice row (a found route's hint, the fork ahead and what is still to be seen beyond it, what a lookout shows) SHALL be shown at least 6 s a page, and as long as the row's own reading time when that is longer, in the order it was said, each once the row has no alert on it. No page's time SHALL run while the screen is covered. An alert SHALL still go over a page at once; a page covered so before it was on show for 3 s SHALL be shown again, once. The same with exactly 1 player, offline.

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

### Requirement: The notice row ranks its lines
Every line the notice row shows SHALL have a rank: a refusal (the answer to the player's own press) above an alert (the raid's warning and its wave, the squall forecast, a found route's hint, the capture's confiscation, a raft the landing took apart, the boatman leaving, a worn hat a squall is about to take or took) above news (a práctica level-up, a recipe learned, the promise, the domino, Ánimo's mark). A line ranked below the one on show SHALL wait in one slot and show, for its own time, when the row comes free; a line ranked at or above it SHALL show at once, and a lower line it covers that is still up SHALL wait in the slot instead and come back with its whole time, to be read from the start; one that had already been up for more than half of its time counts as read and SHALL not come back. A line of equal rank replaces the one on show, which is dropped. The slot holds one line, the newer of two of the same rank, and a lower line never pushes a higher one out of it. A line that has waited 10 s is dropped. While this peer's picture is covered nothing on the row can be read, so its time and the slot's stand still. The resting line (the selected item's effect line) shows only when no line is on show. Solo the same.

#### Scenario: News waits behind an alert
- **GIVEN** a solo player's notice row showing the squall forecast
- **WHEN** a práctica level-up arrives
- **THEN** the forecast stays on show, and the level-up shows after it ends, for its own time

#### Scenario: A refusal over an alert
- **GIVEN** a solo player's notice row showing an alert of 5 s with 3 s left
- **WHEN** a press is refused
- **THEN** the refusal shows at once, and the alert comes back after it for its whole 5 s

#### Scenario: The raid warning keeps news back
- **GIVEN** a solo player on an island whose raid stands gathered at its nest, the warning on the row
- **WHEN** a level-up arrives and 3 s pass
- **THEN** the warning stays on the row the whole time

#### Scenario: Solo, one already read
- **GIVEN** a solo player's notice row showing an alert of 5 s with 2 s left
- **WHEN** a press is refused
- **THEN** the refusal shows at once and the alert does not come back

#### Scenario: Solo, under the landing's fade
- **GIVEN** a solo player whose picture is covered by the fade for 2 s as a line of 5 s goes up
- **WHEN** the picture clears
- **THEN** the line is still up for its 5 s
