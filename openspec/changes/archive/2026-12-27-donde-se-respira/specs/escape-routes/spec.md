## ADDED Requirements

### Requirement: A page ends where one takes a breath
Where a hint on the notice row takes several pages and no sentence ends near an even cut ("A found route's hint"), a page SHALL end on a semicolon or a colon near it, or on a comma. A stop counts, the end of a sentence too, only when what follows it still fits the pages that are left. Only with none of those near SHALL it end at another word, and no page SHALL begin with a bracket while there is another place. The words and the number of pages do not change, and each page stays as long as it takes to read. The same in both languages, with both sizes of letters, and with exactly 1 player, offline.

#### Scenario: Solo, the crocodile's skiff with large letters
- **GIVEN** exactly 1 player, offline, with large letters, on the mangrove key
- **WHEN** the hint of the skiff is told
- **THEN** its first page ends on "an old crocodile guards it:", and the next begins with what it does at dusk

#### Scenario: Solo, a sentence that ends near
- **GIVEN** exactly 1 player, offline
- **WHEN** a hint has the end of a sentence near its middle, what follows it fits the next page, and a colon lies nearer still
- **THEN** the page ends with the sentence
