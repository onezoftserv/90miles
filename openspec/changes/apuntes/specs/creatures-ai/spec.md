# Spec Delta

## ADDED Requirements

### Requirement: What a note in use shows
A note in use SHALL draw, on its owner's screen only and changing nothing in the simulation: for the crab, the red crab, the reef shark, the skinny dog and the border guard, a small mark over each creature of that kind while its synced state is one the note names (the crab seeking or chasing, the red crabs gathering, the shark investigating or circling, the dog hungry, the guard heading for a point); for the patrol boat, a mark on the beach cell its squad rows to, from the moment the dinghy is lowered until it lands. A note not in use, and a kind whose note gives no perk, SHALL draw nothing. The marks read only state every peer already holds, so a client's marks need nothing from the host, and one offline player sees the same.

#### Scenario: Solo, the guard is marked when he heads for a point
- **GIVEN** exactly one offline player with the border guard's note in use
- **WHEN** a guard's state becomes POINT_SEARCH
- **THEN** a mark shows over him; it is gone when he walks his round again, and never shows with the note out of use

#### Scenario: The landing beach
- **GIVEN** a player with the patrol boat's note in use
- **WHEN** the boat's squad starts rowing in to cell (4, 5)
- **THEN** that cell is marked on their screen until the squad is ashore
