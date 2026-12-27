## MODIFIED Requirements

### Requirement: Launch lines
An island layout MAY have a Spanish and an English launch line, and the objective row SHALL show it while the island's raft is built (ui-shell "Objective at launch and at sea"). A launch line has at most 27 characters and never names a secret island. An empty one uses the HUD's default line ("Zarpa pa'l norte"), and an empty English one the Spanish one. The sandbar's is "Zarpa pa'l próximo cayo" ("Set off for the next cay"). Adding or changing one needs no code change.

#### Scenario: The sandbar's launch line
- **GIVEN** the sandbar layout file
- **WHEN** its launch line is read in Spanish and in English
- **THEN** it is "Zarpa pa'l próximo cayo" and "Set off for the next cay"

#### Scenario: A launch line too long
- **GIVEN** an island layout file whose Spanish launch line has 28 characters
- **WHEN** the content check runs
- **THEN** it fails and names the file
