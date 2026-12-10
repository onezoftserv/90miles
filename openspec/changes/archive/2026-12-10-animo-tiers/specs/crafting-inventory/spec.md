# Spec Delta

## ADDED Requirements

### Requirement: Visions from items
An item effect of kind `APPLY_STATUS` whose status is `HALLUCINATING` SHALL be applied by the host: its `chance` is rolled once, and on success it counts as one dose toward forced visions (survival-meters "Forced visions") that start once `count` doses fall within the dose window, lasting the effect's `duration_s` (60 s when it names none). The effect adds nothing to the item's effect line. `APPLY_STATUS` for any other status is still skipped. A lone player's items do the same.

#### Scenario: Solo mushroom and rum
- **GIVEN** one offline player
- **WHEN** they eat a beach mushroom on a roll under 0.4, or take two swigs of rum 10 s apart
- **THEN** visions start: 120 s for the mushroom, 60 s for the rum
