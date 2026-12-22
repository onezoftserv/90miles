## ADDED Requirements

### Requirement: A teammate's hold ring
Over every teammate whose timed hold is under way, every peer SHALL draw the prompt's 10×10 px hold ring, filled as far as that hold has gone: on the host from the hold itself, on a client from the state the host sends. It SHALL be placed like the hidden mark (centred over the body, 3 px above the head or the shown name tag) and SHALL NOT be drawn over this peer's own player, whose ring is its prompt's, nor over a downed player or one who has left the island. The rope mark, the closed eye and the open eye SHALL win over it. The interact prompt and speech bubbles SHALL stack above it as they stack above the other marks. Solo has no teammate, so no ring is drawn over a player.

#### Scenario: A client watches the host climb a palm
- **GIVEN** a host and a client, and the host's player holding interact on a palm with a 2 s climb
- **WHEN** about 1 s has passed
- **THEN** a ring about half full is drawn over the host's player in the client's HUD, and none over the client's own player

#### Scenario: The host watches a client
- **GIVEN** a host and a client, and the client's player holding a timed take-down
- **WHEN** the hold runs on the host
- **THEN** the host's HUD draws a filling ring over the client's player and none over its own

#### Scenario: Solo
- **GIVEN** one offline player holding interact on a palm
- **WHEN** the hold runs
- **THEN** only the prompt's ring fills; no ring is drawn over the player
