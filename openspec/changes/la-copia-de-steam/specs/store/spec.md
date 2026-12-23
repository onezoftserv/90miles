## ADDED Requirements

### Requirement: Steam is asked once and never waited for
The copy of the game made for Steam SHALL ask Steam once, when the game opens, whether it is there, and SHALL keep the answer for that launch. Only one part of the game starts Steam; the others ask that part. No screen, run, save, pause or way out SHALL wait for Steam, and nothing SHALL be said to a player because it is closed, out of date, offline or refuses the account, until they ask for something that needs it. When Steam closes while the game is open, the game SHALL go on as if it had never been there. A copy with no store SHALL ask nothing and touch nothing of Steam's; so tests, bots and recordings, which run from the source, ask nothing either. The same with exactly 1 player, and in a party each copy asks its own.

#### Scenario: Solo, Steam closed
- **GIVEN** exactly 1 player, the Steam copy, and Steam not running
- **WHEN** they open the game and pick "Jugar a solas"
- **THEN** the run starts as in any other copy, with no line about Steam, and is kept and gone on with as always

#### Scenario: Solo, Steam closes halfway
- **GIVEN** exactly 1 player in a run with Steam running
- **WHEN** they close Steam
- **THEN** the run goes on, nothing is said, and from then on the game asks Steam for nothing

#### Scenario: Solo, paused
- **GIVEN** exactly 1 player with the run menu open and the run stopped
- **WHEN** Steam has something to tell the game
- **THEN** it is heard at the next picture, without waiting for the player to go on

#### Scenario: Opened from its folder
- **GIVEN** the Steam copy opened by its program and not from Steam
- **WHEN** the title shows
- **THEN** the game plays without Steam, and it does not close itself nor open Steam

#### Scenario: The copy without a store
- **GIVEN** the Windows copy on a computer where Steam is running
- **WHEN** the game opens
- **THEN** it asks Steam nothing, and Steam does not count it as a game being played

### Requirement: What a copy knows of Steam
The part that starts Steam SHALL tell the rest: whether it is there and, if not, whether it is closed, out of date or refuses; whether there is a line to its servers; whose account it is; the player's name there; its clock; and when its own window opens or closes over the game. The clock SHALL be believed only while there is a line, and SHALL go on from the last hour heard when the line drops, so the date never jumps in the middle of a launch. The log SHALL say in one line whether Steam was there, without the account, the name or Steam's own words.

#### Scenario: Solo, the line drops
- **GIVEN** exactly 1 player with a computer whose clock is a day ahead, and a Steam that has told the hour
- **WHEN** the connection is lost
- **THEN** the hour the game uses goes on from Steam's and does not jump a day

#### Scenario: Solo, never a line
- **GIVEN** exactly 1 player who opened the game with Steam in offline mode
- **WHEN** the game asks for Steam's clock
- **THEN** the answer is that there is none, and the computer's is used

#### Scenario: The player sends their log
- **GIVEN** a Steam copy that opened with Steam closed
- **WHEN** the player uses "Contar un fallo"
- **THEN** the text says that Steam was closed, and holds no account and no Steam name
