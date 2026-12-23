## ADDED Requirements

### Requirement: A whole raft with a name
The work point of a beached raft at its maximum SHALL read "Ponerle algo a" and the raft's name when it has one ("Ponerle algo a La Ya Casi"; "Fit something to La Ya Casi"), and "Arreglar" and the name while there is something to mend. Exactly 1 player, offline, the same.

#### Scenario: Solo, a whole raft with a name
- **GIVEN** one offline player whose raft is called La Ya Casi
- **WHEN** they stand at its work point with the raft at 100, and with it at 40
- **THEN** the prompt reads "[E] Ponerle algo a La Ya Casi", and "[E] Arreglar La Ya Casi"
