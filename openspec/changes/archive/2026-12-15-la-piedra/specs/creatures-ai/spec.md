## ADDED Requirements

### Requirement: Posts round a POI
A creature post rule SHALL be able to name the chains it stands on (none: any), roll a count of posts per island (default 1) and stand its posts within some tiles of a named POI's cell; an island without that POI gets none of its posts. Rules roll in table order, every rule on every island, and a rule of several posts draws its count and all its spots every time, so a new rule at the end moves no other island's posts. The rocky key stands 3–4 gull colonies on rock or cliff within 6 tiles of its bird colony. With exactly 1 player nothing differs.

#### Scenario: The colony is guarded
- **GIVEN** island 4 of `rock_colony` built for a 1-player run, offline, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its creature posts are placed
- **THEN** 3 or 4 gull colonies stand on rock or cliff within 6 tiles of the bird colony, at least 2 tiles from each other and off the colony's cell, and every other rule's posts on that island are the ones it stands when the rocky key's rule does not apply
