## ADDED Requirements

### Requirement: Who speaks of the weather
As a weather starts, the words over a player's head about what it is good for SHALL be said only by whoever can use them: a captive SHALL say what the weather is and nothing of leaving or hiding (of a fog, whose words are about hiding, nothing), and a player who died SHALL say nothing. The weather's window shows its name to all. Each peer says it for its own player. Solo, offline, the same.

#### Scenario: Solo, in the guards' hands
- **GIVEN** exactly one player, offline and captive, on an island with a patrol boat
- **WHEN** a squall starts
- **THEN** their words name the rain, and not that the boat is in port

#### Scenario: Watching from beyond
- **GIVEN** a player who died and watches a friend
- **WHEN** a squall starts
- **THEN** no bubble of theirs shows, and the window reads its name
