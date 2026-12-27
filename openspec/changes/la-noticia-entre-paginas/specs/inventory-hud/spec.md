## ADDED Requirements

### Requirement: News is read between two pages
A page waiting for the notice row SHALL NOT go over news that is on show (a level gained, a recipe learned, what the landing cost the raft): it comes when the news has had its time. An alert SHALL still go over both at once, and a page that answers the player's own press SHALL still show at once. Each player's own screen, the same with exactly 1 player, offline.

#### Scenario: Solo, a level gained at sea
- **GIVEN** one offline player landing with a level gained at sea on an island that has a way off to tell of and a fork ahead
- **WHEN** the picture comes
- **THEN** they read the level for all its time, and then the pages, one after the other

#### Scenario: Solo, news in the middle of a page
- **GIVEN** one offline player reading the first of two pages
- **WHEN** they gain a level
- **THEN** the page ends, the level is said for all its time, and the second page comes after it

#### Scenario: Solo, crabs over news
- **GIVEN** one offline player reading that they gained a level, with a page waiting
- **WHEN** the crabs come
- **THEN** the row says so at once, and then the rest
