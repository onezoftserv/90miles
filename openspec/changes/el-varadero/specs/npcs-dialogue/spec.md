# Spec Delta

## ADDED Requirements

### Requirement: A standing NPC never stands on scenery
When the host chooses the cell of a standing NPC, and when a role chooses a free cell for a box, a sign or a pick-up, a cell that holds scenery (the island's decor, such as a starter POI's ghost net or haul-out) SHALL count as taken, like the palms, the pick-ups and the raft site. Solo alternative: none needed.

#### Scenario: Papo beside the rollers
- **GIVEN** a generated reef whose launch lies on the water beside the haul-out
- **WHEN** the host stands Papo beside the launch
- **THEN** Papo stands on a dry cell within 3 tiles of the haul-out that is not the haul-out's own cell
