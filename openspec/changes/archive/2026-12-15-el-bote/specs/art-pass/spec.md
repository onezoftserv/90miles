## ADDED Requirements

### Requirement: Thrown loot bounces where it lands
A world item drawn flying (loot-fling) SHALL hop once more as it lands, a few whole pixels, then lie still. A remainder with no room in the bag SHALL be drawn dropping from the player's hands to the feet. Neither SHALL change where the item lies or when it can be taken.

#### Scenario: Solo crab kill
- **WHEN** one player offline kills a crab
- **THEN** its meat arcs out, bounces once where it lands and lies still, and can be taken the whole time

#### Scenario: A full bag
- **WHEN** the empty can from a meal has no room in the bag
- **THEN** it drops from the player's hands and bounces at their feet
