## ADDED Requirements

### Requirement: The cutter in the fog
While the weather takes the creatures' sight (fog), the cutter's beam SHALL NOT shine and a vessel it is chasing SHALL be lost at the chase's end. The same holds with exactly 1 player.

#### Scenario: One offline rider stands up under the cutter
- **GIVEN** one offline player standing untied on a raft in fog
- **WHEN** the cutter's sweep passes
- **THEN** no beam shines, the raft is not spotted and the crossing goes on

#### Scenario: Fog comes in during the chase
- **GIVEN** one offline player on a raft the cutter has spotted
- **WHEN** fog comes in before the chase ends
- **THEN** the cutter loses it and nobody is captured

### Requirement: Sharks in the fog
The plan of a crossing that starts in fog SHALL hold no shark pass by chance, and its other dice SHALL be the ones it would have had. The blood of landed fish SHALL draw at most `fog_blood_sharks` (1) more shark passes there than in other weather, never two at once. The final crossing's scripted sharks stay. The same holds with exactly 1 player.

#### Scenario: One offline rider lands two fish in the fog
- **GIVEN** one offline player whose first landed fish drew a shark
- **WHEN** a second fish is landed after that shark has passed
- **THEN** its blood draws another in fog, and none in the calm
