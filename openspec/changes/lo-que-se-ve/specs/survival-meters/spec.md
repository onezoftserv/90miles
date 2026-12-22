## ADDED Requirements

### Requirement: The back of the hut's roof is shade
On an island whose layout says that its hut's roof leans over the ground behind, that ground SHALL be shade: the sun does not heat a player on it, a siesta is allowed there, and it hides them as the hut does. It keeps no rain off and is no cell of the hut to anything that stands, spawns or is drawn by it. The sandbar, its twin bars and the hidden cay have one such row. Solo the same.

#### Scenario: Solo at noon behind the hut
- **GIVEN** one offline player at noon on the row right behind the sandbar's hut
- **WHEN** 5 s pass
- **THEN** their Calor falls

#### Scenario: Two rows behind
- **GIVEN** the same player one row further north
- **WHEN** 5 s pass
- **THEN** they are in the sun
