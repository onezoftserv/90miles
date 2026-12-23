## ADDED Requirements

### Requirement: Felo's thing nearby
A condition of kind `TARECO_HERE` SHALL hold while a heavy find whose row is one of Felo's (`TarecoRow`) lies or is carried on the actor's island, whichever of them it is, and SHALL be false with no session or no heavy finds. It is the last kind of its list, so no condition already saved changes its meaning. With exactly 1 player, offline, the same.

#### Scenario: Solo, on this beach and on the next
- **GIVEN** one offline player with the bust beside the raft on island 2
- **WHEN** the condition is asked there, and again on island 3, where they landed without it
- **THEN** it holds on island 2 and not on island 3

### Requirement: Who would take the big thing
Each person who would take Felo's thing SHALL be a file (`tareco_buyers/`): who they are, from how far they take it (0: from wherever it lies, as Ramón does), what they give, what they give if they ordered it, and the states of their talk that say it. The content check SHALL report a file with no person, a state that person's talk has not, and an item that does not exist. Adding a buyer who stands ashore is a file and the lines in their talk. With exactly 1 player, offline, the same.

#### Scenario: The seven are whole
- **GIVEN** the content catalog
- **WHEN** it loads the seven files
- **THEN** the content check reports nothing, only Ramón's takes it from anywhere, and the other balseros' has nothing for an order
