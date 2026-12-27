## ADDED Requirements

### Requirement: A page ends where one takes a breath
Where a hint on the notice row takes several pages and no sentence ends near an even cut ("A found route's hint"), a page SHALL end on a semicolon or a colon near it, or on a comma. Only with none of those near SHALL it end at another word, and no page SHALL begin with a bracket while there is another place. The words, the number of pages and the time of each do not change. The same in both languages, with both sizes of letters, and with exactly 1 player, offline.

#### Scenario: Solo, the crocodile's skiff with large letters
- **GIVEN** exactly 1 player, offline, with large letters, on the mangrove key
- **WHEN** the hint of the skiff is told
- **THEN** its first page ends on "an old crocodile guards it:", and the next begins with what it does at dusk

#### Scenario: Solo, a sentence that ends near
- **GIVEN** exactly 1 player, offline
- **WHEN** a hint has the end of a sentence near its middle and a colon nearer still
- **THEN** the page ends with the sentence
