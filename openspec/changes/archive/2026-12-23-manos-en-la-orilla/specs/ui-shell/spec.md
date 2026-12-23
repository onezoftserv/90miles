## ADDED Requirements

### Requirement: Free hands ashore are told a job
While the local player stands on an island, free and awake, and the goal row leaves them nothing to do (the others bring what is missing; another hand mends or works the raft; the launch waits for the dark; or the ready raft waits for a teammate who is away from it), the notice row SHALL name one job after a quiet spell, then another after a pause (both data). In order: a drink for the thirstiest teammate, when the player carries one and they do not; then drinks for the trip, a spare plank and rope once the raft is built, food, and watching the patrol boat, each player beginning one further on by their place in the party; then, with the raft ready, a fire on the shore, far from it, to draw the guard; the fishing line, for whoever has one; and a coconut thrown to a friend to bat. A drink is what gives at least `drink_gain` (10) of thirst once it has taken back what it takes, so neither sea water, rum nor beer is one. A job already covered by what the party carries is skipped. Each is said once an island. Nothing is said over another line, an open paper or a screen, while a raid comes or while soldiers are ashore. It changes nothing in the run. With exactly 1 player, offline, the jobs that take a friend are never named.

#### Scenario: Four friends, the raft in the making
- **GIVEN** four players and a raft site that has everything
- **WHEN** a quiet spell passes
- **THEN** the first reads only the goal row, and each of the others a job

#### Scenario: Somebody has work
- **GIVEN** a player whose goal row asks for wood
- **THEN** no job is named, however long they stand

#### Scenario: A thirsty friend
- **GIVEN** Papo's thirst at 20 with nothing to drink, and Yuni with free hands and a coconut
- **THEN** Yuni's next job is to take Papo something to drink

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, by day with the raft built and a patrol boat out
- **WHEN** they wait on their feet
- **THEN** they read, one after another, of drinks, spares and food, and never of a friend, a lookout or the decoy fire
