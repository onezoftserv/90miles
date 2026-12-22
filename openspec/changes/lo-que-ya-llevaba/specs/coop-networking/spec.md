## ADDED Requirements

### Requirement: What a player did before a drop is still theirs
When a player rejoins under a new peer id, the host SHALL hold as theirs what it had written down for them: the seconds slept this night and in a bed this stay, the found texts read this run, the first hearing of a radio, the time an inspector leaves them alone, the rocks and debris that have already cut them in this crossing, and, on every peer, their place in the crossings that ended before the party moves on. Nothing paid once SHALL be paid again for having dropped, and nothing earned SHALL be lost. A game of dominoes ends with the drop. Solo is unchanged: the lone player never drops.

#### Scenario: Slept before the drop
- **GIVEN** Papo has slept a full night's seconds by a fire, before dawn
- **WHEN** his connection drops, he rejoins, and dawn comes
- **THEN** he gets the full night's energy

#### Scenario: Read before the drop
- **GIVEN** Papo has read the diary and gained its Ánimo
- **WHEN** his connection drops, he rejoins and reads it again
- **THEN** its page opens and he gains no Ánimo

#### Scenario: Ashore before the others
- **GIVEN** Papo's crossing has ended and he waits for a rider still at sea
- **WHEN** his connection drops and he rejoins
- **THEN** every peer reads his crossing's result under his new peer id

#### Scenario: Solo
- **GIVEN** one offline player who sleeps in two stretches of one night and reads the diary twice
- **WHEN** dawn comes
- **THEN** both stretches count toward the night and the diary paid once
