## ADDED Requirements

### Requirement: Pointing for the party
A living player ashore, downed or not, SHALL be able to point at a spot. The host SHALL pass it to every peer only when that player is alive and on the island, the spot is within 24 tiles of them, and the quick chat's rate limit allows it. Only the spot is sent. Pointing changes nothing in the run. With exactly 1 player nothing is sent or shown.

#### Scenario: A spot reaches everyone
- **GIVEN** a host and a client on one island
- **WHEN** the client points at a coconut in their view
- **THEN** both peers are told who pointed and where

#### Scenario: Too far or too often
- **WHEN** a player points at a spot 100 tiles away, or a fourth time in one second
- **THEN** no peer is told

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline
- **WHEN** they press the quick-chat button quickly
- **THEN** no mark is shown and nothing is sent
