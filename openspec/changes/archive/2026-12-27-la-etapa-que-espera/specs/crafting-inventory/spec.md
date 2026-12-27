## MODIFIED Requirements

### Requirement: Waiting for a stick is not working
A build SHALL be a player's work only while it can go on: while it lacks something it is made of, whoever is at it has the ordinary hunger and is not shown working, also with the key held at a build with stages (the raft) whose next stage is not all in. Once the last of it is in, whoever put it there, those who are at it and still in reach go on by themselves; at a build with stages, whoever still holds the key. What is in and how far it got stay. With exactly one player, offline, this is the same.

#### Scenario: Solo, one stick in and the night comes
- **GIVEN** one offline player who put one stick in a new Fogata and has no more, beside a fire that lasts the night
- **WHEN** they lie down beside it until dawn
- **THEN** their hunger falls as for anybody who sleeps, not twice as fast, and the hint to lie down says what dawn finds

#### Scenario: Solo, the rest of it comes
- **GIVEN** the same Fogata in the morning
- **WHEN** they put in the last of what was missing
- **THEN** it goes on being built, with the hunger of working

#### Scenario: Solo, the raft's next stage lacks its wood
- **GIVEN** one offline player who has just finished a stage of the raft and holds the key still, with no wood for the next
- **WHEN** they go on holding it
- **THEN** nothing is built, their hunger falls as with the key up, and their hands are not drawn at work
