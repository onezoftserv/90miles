## ADDED Requirements

### Requirement: The smugglers' boat beached beside them
Every peer SHALL draw the smugglers' go-fast boat beached on the sand beside their figure, side-on with its bow toward them and its stern toward the nearer water along their row (east when both are as near or there is none), from frames of its own sheet in the master palette, outlined in black. It SHALL show only while their figure shows and go when they leave. Drawing it never changes any state, and the same holds with exactly 1 player, offline.

#### Scenario: It lies toward the water
- **GIVEN** a crew standing on a beach with shallows 2 tiles to their west and none nearer to the east
- **WHEN** their boat is drawn
- **THEN** it lies west of them, its bow toward them

#### Scenario: A solo player sees it only by night
- **GIVEN** a single offline player on the far island where the smugglers stand
- **WHEN** the night comes, then the day, then the night again
- **THEN** the boat shows by night beside them and not by day, and it goes when they shove off
