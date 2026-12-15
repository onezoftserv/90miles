# Spec Delta

## MODIFIED Requirements

### Requirement: Ride the Gulf Stream
The `gulf_stream` route SHALL be a BUILD_SITE route started by the raft itself (`game/resources/routes/gulf_stream.tres`), needing the raft built and a sender who carries the compass and the charts and is a Maestro or has Navegación 2; it is found by a player carrying the charts. The compass and the charts are read as their capabilities (STEER, NAVIGATE_STREAM), so any item with those capabilities counts for them, and a start refused for one names the tool by what it does. An island offering it SHALL lay a compass and the charts. It takes everyone the raft takes, sails the raft, lasts 40–50 s and rides the Stream's east push of 2 tiles/s (crossing "Riding a current"). The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; a lone navigator launches and stays aboard.

#### Scenario: Solo navigates the Stream
- **GIVEN** exactly one offline player with Navegación 2 on an island offering the Stream, whose next island is the coast cay, with a beached raft
- **WHEN** the player picks up the laid compass and charts, launches the raft and stays aboard
- **THEN** the Gulf Stream route starts, the drift stays 0 and they land on the coast cay with the raft beached

#### Scenario: Refused for a missing tool
- **GIVEN** exactly one offline Maestro with the charts, a beached raft and nothing that steers
- **WHEN** they start the Gulf Stream
- **THEN** nobody leaves and the refusal reads "Te falta con qué llevar el timón."

#### Scenario: The secret instruments never count
- **GIVEN** a player with Navegación 2 carrying the charts and the broken compass
- **WHEN** they launch the raft
- **THEN** the launch is the raft route

#### Scenario: The navigator falls in
- **GIVEN** a solo navigator aboard the Stream
- **WHEN** they are in the water for 20 s
- **THEN** the drift reaches 40 tiles and the crossing is carried past the island
