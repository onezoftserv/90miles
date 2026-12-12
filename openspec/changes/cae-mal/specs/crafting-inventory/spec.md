# Spec Delta

## MODIFIED Requirements

### Requirement: Visions from items
An item effect of kind `APPLY_STATUS` whose status is `HALLUCINATING` SHALL be applied by the host: its `chance` is rolled once, and on success it counts as one dose toward forced visions (survival-meters "Forced visions") that start once `count` doses fall within the dose window, lasting the effect's `duration_s` (60 s when it names none). The effect adds nothing to the item's effect line. `APPLY_STATUS` for POISON, SUNBURN and BLEEDING follows "Harm from items"; for any other status it is still skipped. A lone player's items do the same.

#### Scenario: Solo mushroom and rum
- **GIVEN** one offline player
- **WHEN** they eat a beach mushroom on a roll under 0.4, or take two swigs of rum 10 s apart
- **THEN** visions start: 120 s for the mushroom, 60 s for the rum

## ADDED Requirements

### Requirement: Harm from items
An item effect of kind `APPLY_STATUS` whose status is POISON, SUNBURN (a burn on the skin) or BLEEDING SHALL be applied by the host when the effect's own conditions hold for the player it lands on and its `chance` roll succeeds: the status starts for the effect's `duration_s` (the status's tuned time when it names none) and, when the effect's meter is Health, takes its `amount` of health over that time (survival-meters "Poison and burns drain health"). Raw fish, crab and jutía poison 3 times in 10, canned meat and turtle eggs 2 in 10; the guao's touch burns; an oyster cuts a taker who carries nothing that protects the hands. Noni cures poison; sábila cures the burn and bleeding. A lone player's items do the same.

#### Scenario: Solo, a raw fish that went bad
- **GIVEN** one offline player at 100 health
- **WHEN** they eat a raw fish on a roll under 0.3
- **THEN** they are poisoned, have 90 health 15 s later and 80 when it wears off at 30 s

#### Scenario: Solo, noni
- **GIVEN** one offline player poisoned by bad fish
- **WHEN** they eat noni
- **THEN** the poison ends and no more health drains

#### Scenario: Oysters and gloves
- **GIVEN** two solo players, one carrying gloves
- **WHEN** each picks up oysters
- **THEN** the bare-handed one bleeds and the gloved one does not
