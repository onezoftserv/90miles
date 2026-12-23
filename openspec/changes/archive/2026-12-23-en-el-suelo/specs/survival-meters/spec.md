## ADDED Requirements

### Requirement: Nobody left standing
A downed player SHALL be able to use a reviving cup of their own on themself, as in a solo last stand, while no other player of the run could come to them: every other one is dead, downed too, a captive, disconnected or off the island. The host decides it when the use arrives. Their downed seconds, what they may use (only what revives) and what it gives (30 health, and what the cup gives) are unchanged, and while a teammate stands their own cup is refused as before. A player alone in the run has the last stand instead, with the same way up.

#### Scenario: The whole party on the ground
- **GIVEN** two players downed on an island, one with a rain cup
- **WHEN** that one uses the cup on themself
- **THEN** they stand at 30 health and can help the other

#### Scenario: A friend still stands
- **GIVEN** a downed player with a rain cup and a teammate standing far away
- **WHEN** the downed player tries to use the cup
- **THEN** it is refused and the cup stays

#### Scenario: The friend was taken
- **GIVEN** a downed player with a rain cup whose only teammate is a captive
- **WHEN** they use it on themself
- **THEN** they stand at 30 health

#### Scenario: Alone
- **GIVEN** a solo player, offline, in a last stand with a rain cup
- **WHEN** they use it on themself
- **THEN** they stand at 30 health, as before
