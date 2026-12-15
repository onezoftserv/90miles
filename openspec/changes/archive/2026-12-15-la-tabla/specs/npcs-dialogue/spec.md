# Spec Delta

## ADDED Requirements

### Requirement: Companions and the board
No companion SHALL board a board route: a board carries only the player who rigged it. A companion standing by that refuses the vessel SHALL call out its refusal for that route (`refuse_<route id>`) when its dialogue has lines for it, else its general refusal; Tomás and Marisol have lines for the board. The same holds with exactly 1 player.

#### Scenario: Marisol stays ashore
- **GIVEN** a solo player with Marisol beside them on the sandbar and a rigged board in the trade wind
- **WHEN** the player leaves on the board
- **THEN** Marisol calls out her board refusal and is left behind

#### Scenario: Tomás stays ashore
- **GIVEN** a solo player with Tomás beside them on his reef cay and a rigged board in the trade wind
- **WHEN** the player leaves on the board
- **THEN** Tomás calls out his board refusal and is left behind
