## ADDED Requirements

### Requirement: The furthest mile goes with the run
A kept run, solo or co-op, SHALL hold the furthest mile it got to, a crossing cut short included, and going on with it SHALL count from there: the summary's mile ("How far the run got") is never less than one the run had sailed before it was left. The host SHALL tell the mile to whoever joins, or comes back, so every player's summary shows the same one, and a crossing SHALL sail no further once the run is over. A run kept before SHALL still load, counting from its islands alone. Only a run that landed SHALL read the last mile. The same with exactly 1 player, offline.

#### Scenario: Solo, sent back and then left for later
- **GIVEN** one offline player whom the cutter sent back from mile 40 to an island at mile 28
- **WHEN** they leave the run for later, go on with it another day and die on that island
- **THEN** the summary reads mile 40

#### Scenario: The last crossing cut short
- **GIVEN** one offline player at 98 of 100 of the last crossing
- **WHEN** they close the game, go on with the run and die on the last island
- **THEN** the summary reads mile 89 of 90

#### Scenario: A friend who comes back
- **GIVEN** a host and a guest whose party had sailed to mile 40 and was sent back
- **WHEN** the guest's line falls and they join again
- **THEN** both summaries read the same mile
