## ADDED Requirements

### Requirement: The look of what is kept
Every row of the Recuerdos page SHALL have a picture at its left end, inside the button: a keepsake and a boost their own, each cay and each way off a small scene of its own, each ending read its stamp. A keepsake, a cay or a way off that is not won or seen yet SHALL show its dark shape alone, and an ending not read an empty place; no picture gives a name away. The keepsake or boost looked at SHALL stand larger in a case over its words. The level, the points and the counts of "Lo visto" SHALL have, after their words, one cell for each step, the reached ones lit, as long as the row has room. Each button that turns the page SHALL have the picture of the side it leads to. The three sides SHALL have one size, in Spanish and in English, with every word whole; the list of the last runs SHALL leave out its oldest ones where it would take more rows than stand beside the keepsakes, and the side of the endings SHALL have every one of them. A press on a picture is a press on its row. Drawing only: nothing is sent or saved. The same with exactly 1 player, offline.

#### Scenario: Solo, a keepsake still closed
- **GIVEN** exactly one player offline who never killed a shark
- **WHEN** they look at the grandfather's knife
- **THEN** its row and the case show a knife's dark shape, and the words say how it opens

#### Scenario: Solo, the cays still to see
- **GIVEN** exactly one player offline who has been on the sandbar only
- **WHEN** they turn the page to "Lo visto"
- **THEN** the sandbar's row shows its hut and its palm by day, seventeen rows show each a different dark shape, and one cell of eighteen is lit after "Cayos: 1 de 18"

#### Scenario: Solo, four runs that ended in long words
- **GIVEN** exactly one player offline with two lines of record and four last runs, each ending in more than a row of words
- **WHEN** the page opens
- **THEN** the paper is as tall as its other sides, the newest runs are there, and the side of the endings has the four

#### Scenario: A cay with no picture yet
- **GIVEN** a journey with a cay whose picture nobody has drawn
- **WHEN** its row shows
- **THEN** it has the empty place, and nothing fails

#### Scenario: On a phone
- **WHEN** the page turns to "Lo visto" on a phone
- **THEN** its list and its words take the whole page, and the rows still closed are pale

### Requirement: A prize that the page keeps shows its picture there
On the run summary, the prize for cays seen, ways off used or an ending read for the first time SHALL show the picture that the first of them has on the Recuerdos page.

#### Scenario: Solo, the blue hole
- **GIVEN** exactly one player offline whose run stood on the blue hole for the first time
- **WHEN** the summary shows
- **THEN** the prize "Primera vez en: el hoyo azul." has the hole's little scene
