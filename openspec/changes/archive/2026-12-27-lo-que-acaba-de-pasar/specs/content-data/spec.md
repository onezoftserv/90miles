## ADDED Requirements

### Requirement: The talked-to condition
Content SHALL be able to ask whether the actor has talked to an NPC in this run: the condition kind `TALKED_TO` holds when the host has opened a talk of the NPC `ref_id` for the actor since the run began. `negate` turns it round. The kind goes after the existing ones, so content saved before keeps its meaning. Solo: read the same with one player.

#### Scenario: Solo, before and after
- **GIVEN** one offline player who has never talked to Suset in this run
- **WHEN** `TALKED_TO` is checked for her, and again after a talk with her
- **THEN** it does not hold the first time and holds the second
