## MODIFIED Requirements

### Requirement: Runs talk to each other
When a run ends, by death or by landing, the last line of that player's libreta (the line written on land after a landing) SHALL be saved, in both languages, in `user://perfil.cfg`: a versioned file that holds nothing else and never a name. A run that wrote no line keeps the line before it. A missing, broken or newer-version file reads as empty. On the next run the sandbar, in each of its variants and however it is dressed, SHALL hold a second sign two cells east of the hut note, reading in the sign note "Una hoja de libreta bajo una piedra, pa'l que venga detrás:" and that line; before any run has left one it shows a default line. Each peer shows its own profile's line. Tests SHALL use a scratch path (the profile sits beside the settings file the shell is given), never the real file.

#### Scenario: Solo first run
- GIVEN a 1-player game with no profile file
- WHEN the run starts
- THEN the sandbar note shows the default line

#### Scenario: Solo death leaves a line
- GIVEN a 1-player offline run that reached island 2 and then died
- WHEN the player picks "Otra vez"
- THEN the new run's sandbar note shows island 2's line of the run before, in the game's language, within the sign note's 8 lines

#### Scenario: Solo, the twin bars dressed
- GIVEN a 1-player game whose run starts on the twin bars with their dressing
- WHEN the run starts
- THEN the last run's page lies two cells east of the hut note, which is on the north bar
