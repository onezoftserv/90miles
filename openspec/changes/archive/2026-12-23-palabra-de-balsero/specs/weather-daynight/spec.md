## MODIFIED Requirements

### Requirement: The red tide
On about one run in five, decided by the run seed, the reef islands SHALL carry a red tide for the party's stay: eating oysters, fish (raw or cooked), lobster or conch there SHALL poison on a 60% roll, while crabs, eggs, coconuts and fruit stay safe. Each player SHALL hear, once on each island that has it, that the water smells of it: the words SHALL name fish, oysters, conch and lobster and speak of this cay, not of a day. Any other island SHALL be clear of it, and nothing SHALL be said there.

#### Scenario: A lone player lands on a red reef
- **GIVEN** one offline player on a red-tide run reaching a reef island
- **WHEN** they eat a cooked fish and the roll lands
- **THEN** they are fed and poisoned, and they said the water smells of the red tide

#### Scenario: The next island is clean
- **GIVEN** the same run, the party lands on an island that is not a reef
- **WHEN** they eat a cooked fish
- **THEN** the tide's poison never rolls

#### Scenario: Two red reefs, one after the other
- **GIVEN** one offline player who heard of the red tide on a reef and lands on another reef
- **WHEN** they come ashore
- **THEN** they say it again, for this cay
