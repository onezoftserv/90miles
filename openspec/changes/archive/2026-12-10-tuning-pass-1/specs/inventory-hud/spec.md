# Spec Delta

## MODIFIED Requirements

### Requirement: Which use the button picks
The use button SHALL send the item's first use, on the player themself, with three exceptions read from the item's data: during a solo last stand it sends the item's first use that revives; in co-op, when a teammate who is downed and not dead is within 1 tile and the item has a use that revives others, it sends that use on the nearest such teammate, and the selected item's line adds their name ("[F] Beber: Papo"); and when a condition of the first use does not hold (no blade for a coconut), it sends the item's first later use on oneself that would go through now (the coconut cracked on a rock), with that use's own hold time and effect line. When no later use would go through, the first use stays the plan, so the refusal still names what is missing. When the use it needs does not exist the item counts as having no use.

#### Scenario: Solo last stand
- **GIVEN** a solo player in a last stand holding a rain cup, selected
- **WHEN** they hold F for 1 s
- **THEN** they stand at 30 health and the cup is gone

#### Scenario: Reviving a teammate
- **GIVEN** a co-op player holding a rain cup, selected, 0.5 tiles from a downed teammate
- **WHEN** they hold F for 1 s
- **THEN** the teammate stands at 30 health with thirst 25 higher and the cup is gone; with no downed teammate in reach the player drinks it instead

#### Scenario: Solo coconut with no knife
- **GIVEN** a solo player at thirst 40 holding a coconut and no blade, the coconut selected
- **WHEN** the plan is read
- **THEN** it is the coconut's third use (crack it, 6 s) on the player themself, and not refused

#### Scenario: Solo coconut with no knife and no thirst
- **GIVEN** a solo player at thirst 100 holding a coconut and no blade, the coconut selected
- **WHEN** the plan is read
- **THEN** it is the coconut's first use, refused for the missing blade

#### Scenario: A dead teammate is skipped
- **GIVEN** a co-op player holding a rain cup, selected, 0.5 tiles from a dead teammate and 3 tiles from anyone downed
- **WHEN** they hold F for 1 s
- **THEN** they drink it themself

