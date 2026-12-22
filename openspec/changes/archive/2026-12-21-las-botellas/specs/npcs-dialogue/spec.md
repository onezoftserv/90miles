## ADDED Requirements

### Requirement: The bottle of notes
*Una botella con papeles* (`bottle_note`) SHALL be a handwritten found text of four papers read one at a time, the next unread each read and the first again after the last: a joke about the ninety miles, a cousin the current carried past Florida to Carolina, a packing list for the raft and a curse at the current (with a clean version for "Sin malas palabras"). The papers name no one and give no year, and each fits the sign-note card in both languages. One bottle lies beside the flotsam line of the first generated island the party reaches, once a run. The same with one player offline.

#### Scenario: Paper after paper
- **GIVEN** one offline player at morale 40 on the first generated island of a run, beside its flotsam line
- **WHEN** they pick up the bottle and read it twice
- **THEN** the first read opens the ninety-miles paper, the second the Carolina paper, and their morale is 50

#### Scenario: One bottle a run
- **GIVEN** a run that found the bottle beside the flotsam line on island 3
- **WHEN** the party lands on another island with a flotsam line
- **THEN** no bottle lies beside it

#### Scenario: Clean words
- **GIVEN** one offline player with "Sin malas palabras" on
- **WHEN** they read the paper that curses the current
- **THEN** the card shows its clean version, with no swearing
