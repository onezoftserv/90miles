## ADDED Requirements

### Requirement: A found page by the landing
A found page that names no point of interest SHALL be laid by the landing: on the free dry cell a player can walk to that is nearest the first landing cell and 3 or more cells from it, never on a cell a person, a post or another pick-up has. This holds on drawn islands as on generated ones. Its other rules (`from_island`, `while_flag`, `islands_per_run`, `chance`) stay. It is never laid on the secret cay, which does not count either. With exactly 1 player offline the same.

#### Scenario: Solo, on a drawn island
- **GIVEN** one offline player whose run has the flag of a page with no point of interest, about to land on the coast cay
- **WHEN** the coast cay loads
- **THEN** the page lies on dry ground within 8 tiles of the landing, and every other pick-up of the cay is where it was

### Requirement: The bottle that answers
While the run has `vecino:vuelve:correo`, the found text `respuesta_mar` SHALL lie by the landing of the next island that loads from island 2 on, once a run, whatever the companions do to finds. It SHALL hold one page, the one for the box that was checked at sea. Its first read by a player gives that player 6 Ánimo (the texts' own number, `morale_on_first_read`) and sets the run flag `vecino:correo:leida`. While the run has that flag, a second text, `respuesta_mar_2`, SHALL lie by the landing of the next island that loads from island 3 on, once a run, with its own page for the same box and 6 Ánimo. There is no third. Neither is sold, spoils, or turns up as loot. Solo: one player reads both.

#### Scenario: Solo checks no
- **GIVEN** one offline player who checked no on the crossing from island 1
- **WHEN** they land on island 2, pick up the bottle by the landing and read it
- **THEN** the card shows "Recibido: ahí no hay nadie…" and their Ánimo rises by 6

#### Scenario: Solo, the second on the island after
- **GIVEN** that player, who read the first on island 2
- **WHEN** island 3 loads
- **THEN** the second lies by its landing, and reading it shows the page about the neighbor who snores

#### Scenario: Solo, never read
- **GIVEN** one offline player who left the first one on the sand
- **WHEN** they reach islands 3 to 6
- **THEN** no letter lies on any of them

#### Scenario: Solo, sent back
- **GIVEN** one offline player who checked yes on the first crossing and was sent back to island 1 by the coast guard before landing
- **WHEN** island 1 loads, and later island 2
- **THEN** no letter lies on island 1, and the first lies by the landing of island 2

#### Scenario: Solo, sent back after reading
- **GIVEN** one offline player who read the first on island 2 and was sent back to island 1
- **WHEN** islands 1, 2 and 3 load in turn
- **THEN** the second lies on island 3 and on no other

#### Scenario: Solo, put down on the letter's island
- **GIVEN** one offline player who read the first letter on island 2 and quit there
- **WHEN** they go on another day
- **THEN** island 2 begins again as they reached it, with the letter unread by its landing, and the second comes only once it has been read again

#### Scenario: Solo, put down on the island after
- **GIVEN** one offline player who read the first letter on island 2, landed on island 3 and quit there
- **WHEN** they go on another day
- **THEN** the second letter lies by island 3's landing, and reading the first again gives no Ánimo
