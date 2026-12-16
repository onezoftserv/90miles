## ADDED Requirements

### Requirement: A bundle's kind
An item that a sealed bundle is SHALL name its kind's numbers. An item that names no kind is the jaba's. A kind holds:

- its bundle item;
- the recipe of its open structure;
- the stacks it holds, 1 to 8;
- the hold that ties or closes it;
- what opening it leaves;
- the tags it refuses;
- the pace food inside turns, 0 or above;
- its put, tie and no-room words.

The content check SHALL refuse a kind that does not fit its item:

- its bundle item is not the item that names it;
- its open recipe does not exist, or its left item is named and does not exist;
- its stacks are out of range;
- its pace is below 0;
- one of its words is not in the HUD text.

Solo alternative: none needed; data does not read the party.

#### Scenario: The shipped kinds check clean
- **WHEN** the content check runs over the shipped items
- **THEN** it reports no error for `jaba_amarrada` or `nevera_cerrada`

#### Scenario: A kind on the wrong item
- **GIVEN** an item that names the cooler's kind but is not `nevera_cerrada`
- **WHEN** the content check runs over it
- **THEN** it reports that the kind's bundle item is another item

#### Scenario: A kind with a word the HUD lacks
- **GIVEN** a kind whose no-room word is not in the HUD text
- **WHEN** the content check runs over the item that names it
- **THEN** it reports the missing word

### Requirement: A loot row laid last on its own dice
A loot row laid last (content-data "A loot row laid last") MAY also be marked to roll dice of its own (`own_dice`). Such a row SHALL:

- be laid after every row laid last on the shared dice, in the order its POIs were placed and its rows are listed;
- roll from a seed of its own, made from the island's pick-up seed, its POI's id and its place in that POI's loot;
- otherwise keep every rule of a row laid last: around its POI's anchor, on free cells, as many units as fit, never failing the island's attempt.

So adding a row on its own dice moves nothing laid before it, not even a row laid last on the shared dice, whose draws it no longer takes. The content check SHALL refuse a row with dice of its own that is not laid last.

Data only: no script change is needed to mark another row. Solo alternative: none needed; generation does not read the party.

#### Scenario: Own dice move no other late row
- **GIVEN** island 3 of `mangrove_maze` in its standard look, whose hideout lays its stash last on the shared dice
- **WHEN** it is generated for the same run seed with and without the tour boat's cooler row, laid last on its own dice
- **THEN** the stash and every other pick-up lie in the same cells, and only the cooler is added

#### Scenario: Own dice on a row not laid last
- **GIVEN** a POI loot row marked to roll dice of its own but not laid last
- **WHEN** the content check runs over the POI
- **THEN** it reports the row
