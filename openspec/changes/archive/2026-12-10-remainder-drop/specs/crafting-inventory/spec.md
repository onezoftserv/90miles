# crafting-inventory (delta: remainder-drop)

## ADDED Requirements

### Requirement: A remainder with no room
When the last use of an item leaves a remainder item and the player's inventory cannot take it (no slot, or the weight limit), the host SHALL lay the remainder on the ground where the player stands, as an ordinary pick-up that every player sees and anyone may take. It SHALL NOT be lost without a trace on an island. On a crossing, where nothing can lie on the ground, the remainder is lost. A remainder that fits goes into the inventory as before. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, an empty can and a full bag
- **GIVEN** one offline player on an island with two canned foods in one slot and every other slot full
- **WHEN** they finish one can
- **THEN** one can is left in its slot, and a pot lies on the ground where they stand

#### Scenario: Room in the bag
- **GIVEN** a player with one canned food and empty slots
- **WHEN** they finish the can
- **THEN** the pot is in their inventory and nothing is laid on the ground
