# Spec Delta

## ADDED Requirements

### Requirement: Maximum Salud
Every player SHALL have a maximum Salud, 100 at the start of a run (data). Salud SHALL never rise above it, and lowering it takes Salud down to it at once. The maximum SHALL reach every peer with the player's other meters, including a peer that joins later. Nothing but a promise changes it during a run.

#### Scenario: Salud keeps under its maximum
- **GIVEN** a player whose maximum Salud is 80 with Salud 80
- **WHEN** they gain 50 Salud, then lose 30, then gain 10
- **THEN** Salud is 80, then 50, then 60

#### Scenario: One offline player starts full
- **GIVEN** one offline player starting a run
- **WHEN** the run begins
- **THEN** their maximum Salud is 100 and their Salud is 100

### Requirement: La promesa
The Virgencita's set piece SHALL have a promise point beside it, at the same place on every peer. A living player on their feet who has made no promise this run MAY hold interact there for 3 s; the host then lowers that player's maximum Salud by 20 for the rest of the run and they are owed one time of getting up alone. The host SHALL refuse a second promise in the same run, a promise from a player who is down or dead, and one that would leave the maximum under 40; the prompt SHALL NOT be offered in those cases. The promise is each player's own. A promise that is owed is kept once: the host stands the player up with 15 Salud and the promise is spent. When it is kept depends on who could have helped:
- Solo (exactly 1 player, or the last player alive): the moment Salud reaches 0, on land or at sea, with no last stand. This is the solo alternative to a teammate's revive.
- Co-op (another player alive): the player goes down as always; if the downed timer ends without a revive, the promise is kept in place of dying. A teammate's revive leaves the promise owed.
A keepsake's free revive is used before the promise.

#### Scenario: One offline player makes the promise and it saves them
- **GIVEN** one offline player with Salud 100 at the Virgencita
- **WHEN** they hold interact at the candle for 3 s, and later their Salud reaches 0
- **THEN** after the hold their maximum Salud is 80 and the prompt is gone; at 0 they are not in a last stand and not dead, their Salud is 15 and the promise is spent

#### Scenario: Solo, the second time is the ordinary last stand
- **GIVEN** a solo player whose promise was kept
- **WHEN** their Salud reaches 0 again on land
- **THEN** their last stand begins

#### Scenario: Co-op, nobody comes
- **GIVEN** a player with a promise owed and a living teammate
- **WHEN** their Salud reaches 0 and the downed timer runs out
- **THEN** they were downed for the whole timer, then stand with 15 Salud; the promise is spent

#### Scenario: Co-op, a teammate comes
- **GIVEN** a downed player with a promise owed
- **WHEN** a teammate revives them
- **THEN** they stand with the revive's Salud (never above their maximum) and the promise is still owed

#### Scenario: One promise a run
- **GIVEN** a player who made a promise on island 2
- **WHEN** they reach another Virgencita on island 4
- **THEN** no promise is offered and their maximum Salud is still 80

#### Scenario: A client cannot promise by saying so
- **GIVEN** a host and a client at the Virgencita
- **WHEN** the client's copy of the point reports a hold the host did not see
- **THEN** nothing changes on any peer
