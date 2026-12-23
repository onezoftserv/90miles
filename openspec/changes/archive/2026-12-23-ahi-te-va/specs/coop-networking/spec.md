## ADDED Requirements

### Requirement: Throwing to a teammate
A player ashore SHALL be able to throw one unit of an item to a teammate farther than arm's reach and up to 6 tiles away. The client names only its own slot and the teammate's peer; the host applies the hand-over's checks over that range, with 1 tile more for the steps taken since, and refuses when a wall stands between or the thing is being worn. The teammate catches it unless they are at a timed job or resting; somebody in deep water always does. One not caught lies at their feet with its uses and freshness.

Every peer SHALL be told who threw what to whom and whether it was caught. The thrower calls out a line, at most once in 20 s, and a teammate who did not catch it says one. It never hurts. The numbers and the lines are data (`toss_tuning.tres`), in Spanish and English. Solo there is nobody to throw to, and the host refuses it.

#### Scenario: Caught
- **GIVEN** a client's player with 2 coconuts and the host's player 4 tiles away with free hands
- **WHEN** the client throws one
- **THEN** the host's player has it, the client keeps one, and both peers see it fly

#### Scenario: Hands full
- **GIVEN** a teammate climbing a palm 4 tiles away
- **WHEN** a knife with 7 uses left is thrown to them
- **THEN** it lies at their feet with 7 uses, they go on climbing unhurt, and they say something about it

#### Scenario: Out of range
- **GIVEN** a teammate 8 tiles away
- **WHEN** a client asks to throw them something
- **THEN** nothing moves and the host answers why

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline
- **WHEN** a throw to themself is asked for
- **THEN** it is refused and nothing moves
