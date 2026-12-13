# Spec Delta

## ADDED Requirements

### Requirement: The board on the reef
The board (`routes/tabla.tres`) SHALL be an item-use route of `tabla_vela`: it needs the trade wind; each rider SHALL carry a `tabla_vela` of their own, which the start spends, and not be bleeding; a nearby player without one stays. Vessel BOARD, 60 per board, lost on arrival, riders landing 10–20 tiles apart; 30–40 s; sharks ×1.3; the trade wind's current ×1.5; a squall or a shark throws the rider off. It is found by holding a board. The reef chain SHALL roll it (weight 0.4, never guaranteed) with the rental shack `caseta_alquiler` as its starter: a workbench with shade, 1–2 boards, a tarp, hardwood and 2 rope. `tabla_vela` is crafted at a workbench from a board, a tarp, hardwood and 2 rope in 60 s. One player can finish it alone.

#### Scenario: Solo rigs and sails
- **GIVEN** a solo run on a reef that rolled the board
- **WHEN** the player picks up the shack's pieces, rigs the board at its bench for 60 s and uses it in the trade wind
- **THEN** the route starts for that player alone, the board is spent, and they land on the next island without it

#### Scenario: Calm or bleeding
- **GIVEN** a player holding a rigged board
- **WHEN** they use it in calm weather, or while bleeding in the trade wind
- **THEN** nothing starts and nothing is spent

#### Scenario: One board, two players
- **GIVEN** a host with a rigged board and a client beside them with none, in the trade wind
- **WHEN** the host uses the board
- **THEN** only the host leaves, on both peers, and the client stays ashore

### Requirement: A rolled starter that does not fit
A picked route row that names a starter POI SHALL have it placed by the island generator's starter stage (after every other placement, on its own stream, so nothing else on the island moves) and recorded as the route's start; when the row marks its starter as required and the POI fits nowhere, the route SHALL not be offered on that island.

#### Scenario: The shack comes with the board
- **GIVEN** the reefs of the first 30 run seeds
- **WHEN** one of them offers the board
- **THEN** it has the rental shack as the board's start, its bench on the shack's anchor and its pieces, and the raft is still offered first
