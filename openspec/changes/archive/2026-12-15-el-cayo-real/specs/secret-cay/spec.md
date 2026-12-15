## ADDED Requirements

### Requirement: The pieces in real runs
On a run the existence roll says holds the secret, the map SHALL lie concealed on a hiding spot of the earlier of its two journey islands and the compass on the later one, the compass by the kind of spot the map's text names when the island has one. A run that does not hold it, and an island as drawn (seed 0), SHALL hold no piece.

#### Scenario: A lone player finds the map
- **GIVEN** one offline player on a run whose map lies on the coast cay
- **WHEN** they reach the coast cay
- **THEN** the map lies concealed there, and its text names where the compass hides

### Requirement: The crossing to the cay
Once the party carries both pieces between them, the crossing out of any journey island but the last SHALL land on the secret cay, once a run. The cay SHALL keep the index of the island it was reached from and lead back to the journey's next island.

#### Scenario: A lone player carries both pieces
- **GIVEN** one offline player on island 3 holding the map and the compass
- **WHEN** they cross
- **THEN** they land on the secret cay, and the crossing from there lands on island 4
