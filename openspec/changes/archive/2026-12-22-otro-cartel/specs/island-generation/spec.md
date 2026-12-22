## ADDED Requirements

### Requirement: Another sign on the next island
A paraje MAY list further signs, each in Spanish with its English. The run seed SHALL roll which of its signs comes first, by a seeded integer draw, and each island of the journey SHALL take the next, so two islands in a row that stand the same paraje never say the same, on every peer alike. The camp of the ones who left, the stranded boat and the raft for sale have three signs each. The same with exactly 1 player, offline.

#### Scenario: Solo at the second camp
- **GIVEN** one offline player who read the camp's sign on island 1
- **WHEN** they find a camp of the ones who left on island 2
- **THEN** its sign is another one's

#### Scenario: One sign only
- **GIVEN** a paraje that lists no further signs
- **WHEN** it stands on any island
- **THEN** it says its one sign
