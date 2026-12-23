## ADDED Requirements

### Requirement: A repair goes at the mender's pace
Every hold that is a repair (a stranded boat's freeing hold and its care steps with a hold of their own, a broken well's fix, a cut generator's) SHALL be divided by how many times as fast the player who holds it mends the raft: the factor of their oficio and its manía, their level of Construcción and a song they hear. With the pliers' half and a mending companion's factor everything multiplies, as at the raft. Every part SHALL be read from what the owning peer holds too, so the ring it draws is the host's hold. Loading fuel, freeing an animal and holds that are no repair keep their time. The same with exactly 1 player, offline.

#### Scenario: Solo, a Mecánico at every repair
- **GIVEN** one offline Mecánico with no level of Construcción and empty hands, and one offline player with no oficio that mends
- **WHEN** each holds the wreck's bail (10 s), a broken well's fix (6 s) and a cut generator's
- **THEN** the Mecánico holds half as long at each, as at the raft

#### Scenario: Solo, with Papo and the pliers
- **GIVEN** one offline Mecánico with pliers in hand and Papo beside the well
- **WHEN** they fix the well
- **THEN** the 6 s fix takes 0.75 s

#### Scenario: A client's ring is the host's hold
- **GIVEN** a host and a client who is a Mecánico at a broken well with a rope
- **WHEN** the client holds interact
- **THEN** the ring on the client's screen fills in the time the host counts

## MODIFIED Requirements

### Requirement: Pliers make repairs quicker
A player with a tool in hand whose verb works repairs (the pliers' REPAIR: half the hold, no wear) SHALL hold half as long on a repair hold: a repair route's freeing hold and its care steps that have a hold of their own (the ones a mending companion shortens), a broken well's fix, a cut generator's fix, and a mend of the raft (the plain one, the Amarre marinero and the Calafateo). It multiplies with a mending companion's shortening. A stage whose own tool verb already sets its hold (the almendrón's shaft) keeps that hold with no second half. The tool never wears for it, and the hold's ring on every peer shows the host's hold. Solo: the one offline player bails, fixes and mends alone at that pace.

#### Scenario: Solo bails the wreck in half the hold
- **GIVEN** one offline player at the sandbar's wreck, which bails in 10 s
- **WHEN** they take pliers in hand and hold interact 5.2 s
- **THEN** the wreck is bailed and asks for nails, and the pliers lost no use

#### Scenario: A broken well
- **GIVEN** a broken well whose fix holds 6 s and a player carrying its rope
- **WHEN** the player takes pliers in hand
- **THEN** the fix holds 3 s, and fixing it wears the pliers nothing

#### Scenario: Solo, a mend of the raft
- **GIVEN** one offline Pescador at a worn raft with a mend's driftwood and rope
- **WHEN** they work it with pliers in hand
- **THEN** the 10 s mend takes 5 s and the pliers lose no use; a fitting takes what it took before

### Requirement: Ride the Gulf Stream
The `gulf_stream` route SHALL be a BUILD_SITE route started by the raft itself (`game/resources/routes/gulf_stream.tres`), needing the raft built and a sender who carries the compass and the charts and is a Maestro or has Navegación 2; it is found by a player carrying the charts. The compass and the charts are read as their capabilities (STEER, NAVIGATE_STREAM), so any item with those capabilities counts for them, and a start refused for one names the tool by what it does. An island offering it SHALL lay a compass and the charts. It takes everyone the raft takes, sails the raft, lasts 40–50 s and rides the Stream's east push of 2 tiles/s (crossing "Riding a current"). The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; a lone navigator launches and stays aboard.

#### Scenario: Solo navigates the Stream
- **GIVEN** exactly one offline player with Navegación 2 on an island offering the Stream, whose next island is the coast cay, with a beached raft
- **WHEN** the player picks up the laid compass and charts, launches the raft and stays aboard
- **THEN** the Gulf Stream route starts, the drift stays 0 and they land on the coast cay with the raft beached

#### Scenario: Refused for a missing tool
- **GIVEN** exactly one offline Maestro with the charts, a beached raft and nothing that steers
- **WHEN** they start the Gulf Stream
- **THEN** nobody leaves and the refusal reads "Te falta con qué saber dónde queda el Norte (con las cartas, aguantas el rumbo)."

#### Scenario: The secret instruments never count
- **GIVEN** a player with Navegación 2 carrying the charts and the broken compass
- **WHEN** they launch the raft
- **THEN** the launch is the raft route

#### Scenario: The navigator falls in
- **GIVEN** a solo navigator aboard the Stream
- **WHEN** they are in the water for 20 s
- **THEN** the drift reaches 40 tiles and the crossing is carried past the island
