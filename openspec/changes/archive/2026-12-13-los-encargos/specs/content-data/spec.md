# Spec Delta: content-data (los-encargos)

## ADDED Requirements

### Requirement: A condition on the item in hand
Content SHALL be able to ask what the actor holds in hand: the condition kind `ITEM_IN_HAND` holds while the actor's selected slot holds the item `ref_id` (at least `amount` of it, 1 when `amount` is 0) and never for the same item packed in another slot; `negate` turns it round. The kind goes after the existing ones, so content saved before keeps its meaning. Solo: one offline player's own hand is read, as any player's.

#### Scenario: Solo, in hand
- **GIVEN** one offline player whose selected slot holds the uncle's watch
- **WHEN** an `ITEM_IN_HAND` condition on `reloj_del_tio` is checked for them
- **THEN** it holds, and the same condition with `negate` does not

#### Scenario: Packed, not in hand
- **GIVEN** the same player with the watch in another slot and driftwood selected
- **WHEN** the condition is checked
- **THEN** it does not hold, while `HAS_ITEM` on `reloj_del_tio` does

#### Scenario: Older content keeps its kinds
- **GIVEN** the shipped content
- **WHEN** it loads with the new kind added
- **THEN** every condition saved before reads the same kind as before
