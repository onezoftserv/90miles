## MODIFIED Requirements

### Requirement: The card says a status's risk
A use whose effect poisons, burns or cuts SHALL say it on its card's use line: the status's word ("veneno"), or "A veces veneno" when it is a chance. The card and the effect line SHALL say each status once, however many of the use's effects can bring it, and only while one of them can reach the player who holds the item: the red tide's poison while the red tide is on, a raw fish's on anyone but a Pescador. What picking an item up does reads once on its warning row ("Ojo al cogerlo: quemadura").

#### Scenario: Raw fish
- **GIVEN** a raw fish's card
- **WHEN** it shows
- **THEN** its use line says "A veces veneno"

#### Scenario: Solo, a cooked fish on a clean shore
- **GIVEN** a solo player with a cooked fish on an island without the red tide
- **WHEN** they read its card and its effect line
- **THEN** neither speaks of poison; under the red tide both say "A veces veneno", once

#### Scenario: Solo, a Pescador's raw fish
- **GIVEN** a lone Pescador with a raw fish
- **WHEN** they read its effect line
- **THEN** it says no poison, and says it once under the red tide
