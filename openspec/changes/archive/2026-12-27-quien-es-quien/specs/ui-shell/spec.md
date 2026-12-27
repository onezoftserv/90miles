## MODIFIED Requirements

### Requirement: The page of what has been seen
The Recuerdos page SHALL have a third side, "Lo visto", behind a button of its own, with three lists: the journey's cays, each variant apart, the ways off a cay, and the people a run may meet ("Who is who"), each heading with how many of how many. A row seen SHALL show its name; one not seen SHALL read "¿?", a cay with its first mile, paler and still able to take the focus. Beside the lists the focused row SHALL say what it is and how many times, or where to look for it, and never the name of what was not seen. Under the page, in view wherever the lists are scrolled, one line SHALL say how many of how many cays, ways off and people the player has seen, used and met, and that the last two are further down; the people are the ones who remember a player from one run to the next and wait on some cay, and whoever waits on none is listed and counted only once met. The page SHALL open on its first heading with the focus on the first row not seen. It works with keys, pad and mouse, the same with exactly 1 player, offline.

#### Scenario: Solo, first look
- **GIVEN** exactly one player offline who has only stood on the sandbar and left by raft
- **WHEN** they press "Lo visto"
- **THEN** the first list reads "Cayos: 1 de 18" with *El banco de arena* by name and the rest as "¿? · milla N", the second "Maneras de salir: 1 de 15", the third "Gente: 0 de 25", the focus is on the first "¿?", and the line under the page reads "Cayos: 1 de 18 · Más abajo, maneras de salir: 1 de 15 y gente: 0 de 25"

#### Scenario: All of it
- **GIVEN** a profile that has seen every cay and every way off and met everybody
- **WHEN** the page opens
- **THEN** no row reads "¿?" and the note is "Ya lo viste todo. Ahora te toca contarlo."

### Requirement: The look of what is kept
Every row of the Recuerdos page, but for those of "La balsa", whose raft shows what is looked at, SHALL have a picture at its left end, inside the button: a keepsake and a boost their own, each cay and each way off a small scene of its own, each person their face, each ending read its stamp. A keepsake, a cay, a way off or a person that is not won, seen or met yet SHALL show its dark shape alone, and an ending not read an empty place; no picture gives a name away. The keepsake or boost looked at SHALL stand larger in a case over its words. The level, the points and the counts of "Lo visto" SHALL have, after their words, one cell for each step, the reached ones lit, as long as the row has room. Each button that turns the page SHALL have the picture of the side it leads to. The three sides SHALL have one size, in Spanish and in English, with every word whole; the list of the last runs SHALL leave out its oldest ones where it would take more rows than stand beside the keepsakes, and the side of the endings SHALL have every one of them. A press on a picture is a press on its row. Drawing only: nothing is sent or saved. The same with exactly 1 player, offline.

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
On the run summary, the prize for cays seen, ways off used, people met or an ending read for the first time SHALL show the picture that the first of them has on the Recuerdos page.

#### Scenario: Solo, the blue hole
- **GIVEN** exactly one player offline whose run stood on the blue hole for the first time
- **WHEN** the summary shows
- **THEN** the prize "Primera vez en: el hoyo azul." has the hole's little scene

#### Scenario: Solo, two new faces
- **GIVEN** exactly one player offline who met Mirta and then Tito for the first time in this run
- **WHEN** the summary shows
- **THEN** the prize that names them has Mirta's face

### Requirement: A postcard of each cay seen
On "Lo visto", the cay in focus SHALL show a view of itself over its words, held on the page by its corners, once the player has been there; before that, the empty place it will have, and nothing of the cay. The view is the game's own picture of the cay, a pixel for a pixel, in the master palette. A way off SHALL show the little scene of its row three times the size, or its dark shape while it was never used. A person SHALL show whole, from head to feet, three times the size, as they stand in the world, or their dark shape while they were never met; the captain, who stands on no cay, shows his portrait. Every cay of the journey and each of its variants SHALL have its postcard; one that has none yet shows its little scene. The page SHALL keep its size with each of them, every word whole, in Spanish and in English, on a computer and on a phone. The postcards SHALL be in memory only while the page is. Drawing only: nothing is sent or saved. The same with exactly 1 player, offline.

#### Scenario: Solo, the sandbar again
- **GIVEN** exactly one player offline who has been on the sandbar
- **WHEN** they look at it on "Lo visto"
- **THEN** the hut with its hammock, the beach and the sea stand over its words, held by four corners

#### Scenario: Solo, a cay still to see
- **GIVEN** exactly one player offline who never saw the blue hole
- **WHEN** its row has the focus
- **THEN** the page has an empty place with its edge marked and "¿?", and the words say around which mile it is

#### Scenario: A way off
- **GIVEN** exactly one player offline who once left on the turtle and never on the dolphins' wake
- **WHEN** they go from one row to the other
- **THEN** the turtle's scene shows large and in colour, and the other's as a dark shape

#### Scenario: On a phone
- **WHEN** the fishing village's row has the focus on a phone, in Spanish or in English
- **THEN** its postcard and all its words are on the page, over the buttons

#### Scenario: Solo, somebody met and somebody not
- **GIVEN** exactly one player offline who once met Old Tomás and never Mirta
- **WHEN** they go from one row to the other
- **THEN** he stands there with his straw hat, and she as a dark shape with the shape of her headscarf
