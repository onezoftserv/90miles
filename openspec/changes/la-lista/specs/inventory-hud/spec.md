## ADDED Requirements

### Requirement: The crafting list answers where you look
The highlighted row of the crafting list (bench or raft) SHALL stand a couple of pixels right of the other rows. A choice the list refuses SHALL shake its row sideways in whole pixels for about a quarter of a second and then settle, besides showing the refusal line.

#### Scenario: Solo, short of wood
- **WHEN** one player offline chooses a dimmed recipe at the bench
- **THEN** its row shakes, "Te faltan materiales." shows, and the list stays open
