## ADDED Requirements

### Requirement: Waiting for a stick is not working
A build that asks for no holding (a Fogata, a rain catcher) SHALL be a player's work only while it can go on: while it lacks something it is made of, whoever is at it has the ordinary hunger and is not shown working. Once the last of it is in, whoever put it there, those who are at it and still in reach go on by themselves. What is in and how far it got stay. With exactly one player, offline, this is the same.

#### Scenario: Solo, one stick in and the night comes
- **GIVEN** one offline player who put one stick in a new Fogata and has no more, beside a fire that lasts the night
- **WHEN** they lie down beside it until dawn
- **THEN** their hunger falls as for anybody who sleeps, not twice as fast, and the hint to lie down says what dawn finds

#### Scenario: Solo, the rest of it comes
- **GIVEN** the same Fogata in the morning
- **WHEN** they put in the last of what was missing
- **THEN** it goes on being built, with the hunger of working
