# Spec Delta

## ADDED Requirements

### Requirement: La cruz
When a player dies on walkable land of the island, the host SHALL stand a cross on that cell on every peer, a joiner included: a flavour sign whose text is one epitaph from the epitaph pool, in Spanish and English, that names nobody, gives no cause and holds no number. A player who dies as a rider of a crossing, in the water or off the island's ground leaves no cross. The cross carries the cross aura (see "Ánimo auras"). When a living player reads a cross of this run and puts the note away, one line from the visit pool is written in that player's libreta, once per cross per run, on their own peer. At most 16 crosses stand on an island. A teammate is needed to visit a cross; the solo alternative is "The cross a run before left" (endings-progression).

#### Scenario: A cross where a teammate fell
- **GIVEN** two players on island 2, one of them standing on a sand cell
- **WHEN** that one dies
- **THEN** a cross stands on the centre of that cell with an epitaph of the pool in both languages, and 1 tile from it the survivor is in its aura

#### Scenario: The sea keeps no cross
- **GIVEN** two players, one of them in deep water
- **WHEN** that one dies
- **THEN** no cross stands, and the survivor carries the death all the same

#### Scenario: Every peer has it
- **GIVEN** a host and a client on island 3
- **WHEN** the host's player dies on land
- **THEN** the client has a cross at the same position with the same epitaph, and a player who joins afterwards has it too

#### Scenario: A visit is written once
- **GIVEN** a survivor reading a teammate's cross
- **WHEN** they put the note away, then read it and put it away again
- **THEN** their libreta gained one line, from the visit pool
