# Spec Delta

## ADDED Requirements

### Requirement: El Tigre circles the yachts
On a yacht graveyard the host SHALL post the island's El Tigre, spawned by her own rule, at the middle of the six yachts with a home range that reaches 4 tiles past the farthest: her patrol goals are drawn there, and driven off she comes back to it. Her hunt, tell, strike and drive-off are unchanged. With no El Tigre on the island nothing is posted. The same holds for exactly 1 player.

#### Scenario: Solo, she keeps to the yachts
- **GIVEN** a yacht graveyard at island 5 with one offline player ashore
- **WHEN** four minutes pass
- **THEN** El Tigre has swum within 5 tiles of at least five of the yachts and is still by them
