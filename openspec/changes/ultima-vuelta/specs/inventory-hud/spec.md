## ADDED Requirements

### Requirement: A notice of two rows is not cut by an open window
While a window open over the run reaches down to where the first row of a notice of two rows stands, such a notice SHALL stand lower, on the selected item's line, which waits until the notice goes. A notice of one row, and one with no window over it, SHALL stand where it did. The same with exactly 1 player, offline.

#### Scenario: Solo with the crafting list open
- **GIVEN** exactly one player offline with the crafting list open
- **WHEN** a notice of two rows comes
- **THEN** both rows are read whole under the list, the item's line is not drawn meanwhile, and it is back when the notice goes
