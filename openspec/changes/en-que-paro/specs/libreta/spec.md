## MODIFIED Requirements

### Requirement: The libreta in the run summary
The run summary SHALL show, under the players' rows, this peer's libreta so far under "La libreta": each line beside its day and mile, in order, all the lines starting at the same column. A run that wrote no line shows no libreta.

#### Scenario: Solo death on island 2
- GIVEN a 1-player offline run that reached island 2 and died there
- WHEN the summary shows
- THEN it lists island 2's line under "La libreta", below the player's row

#### Scenario: Solo death on the sandbar
- GIVEN a 1-player offline run that died on island 1
- WHEN the summary shows
- THEN it shows no libreta
