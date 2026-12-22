## ADDED Requirements

### Requirement: Sounds have words
Each sound in the bank SHALL carry the words that name what is heard, in Spanish and in English, of at most 15 letters, unless the screen already tells what it tells (a bed, a score, the player's own body and work, a menu). The verification checks SHALL fail for a sound that has no words and is not on their list of such sounds. The words SHALL name the sound and not its source when several sources share it.

#### Scenario: A new sound with no words
- **GIVEN** a sound added to the bank with no words
- **WHEN** the verification checks run
- **THEN** they fail and name it, until it gets its words or a place on the list
