## MODIFIED Requirements

### Requirement: Gear references only content that exists
The batch's items SHALL refer only to content that is shipped. A rule that needs content not yet built is left out and logged in `TASKS.md` under the batch that builds that content: hutía in the snare, the creatures that react to sandals, the spear or shiny items, the rock and stick some recipes need, and background starting kits.

#### Scenario: No dangling reference
- **WHEN** the content check runs over the batch
- **THEN** no item of the batch names a missing item, creature, weather or background, the net catches only the two crabs (the land crab and the red one) and the snare those and the hutía

#### Scenario: The follow-ups are logged
- **WHEN** `TASKS.md` is read after this change
- **THEN** the creature batches, the recipes batch and the backgrounds batch each list the rule or item they must add for this batch's gear
