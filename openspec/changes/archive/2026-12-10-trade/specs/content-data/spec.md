# Spec Delta

## ADDED Requirements

### Requirement: Trade value
Every item SHALL have a trade value, a whole number of 0 or more, read through one rule: the item's own `trade_value` when it is above 0; 0 when it is below 0; otherwise the value its category has in the trade value table (`npc_trade_values.tres`). An item a player cannot pick up, and an item whose nature is still hidden from the player, SHALL be worth 0. Food and things with no other use both have a value. Adding or changing a value SHALL need no code change.

#### Scenario: Food and junk both count
- **GIVEN** the shipped items
- **WHEN** the value of a coconut and of the chavitos is read
- **THEN** the coconut is worth its category's value (2) and the chavitos their own (5)

#### Scenario: A fixed thing is worth nothing
- **GIVEN** an item with `can_pick_up` false
- **WHEN** its value is read
- **THEN** it is 0
