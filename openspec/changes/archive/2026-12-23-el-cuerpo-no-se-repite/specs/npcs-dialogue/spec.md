## MODIFIED Requirements

### Requirement: Nobody starts over
The profile SHALL keep the ids of the last 1000 lines that its player read in earlier runs, said to them by people and companions, by themselves or by a teammate, each once, the last read at the end. A run counts for this however it ended: finished, given up, left by a guest, or kept and then replaced by a new one. They SHALL reach the host with the player's keepsakes, bounded there and taken once a run, and each player SHALL be talked to by their own past. A state whose pick is `CYCLE` SHALL give a player first the lines they have not heard in the runs before, in file order, and then the ones heard longest ago; a player with nothing behind them hears the list in file order. Among the entries of one state that hold with the same priority and the same conditions, the one whose first line the player has not heard, or heard longest ago, SHALL play. Priority and conditions SHALL decide first: a line that answers this run is never held back because it was heard. It chooses words only. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the next run
- **GIVEN** a 1-player offline profile whose last run heard Ramón's first two `chat` lines
- **WHEN** the next run's player chats with him
- **THEN** he says the third

#### Scenario: Solo, all heard
- **GIVEN** a lone player who has heard every line of a rotating list in earlier runs
- **WHEN** they chat
- **THEN** the line heard longest ago plays

#### Scenario: What happened this run
- **GIVEN** a lone player who has heard Ramón's greeting about the photo in an earlier run
- **WHEN** they meet him with the photo in hand
- **THEN** he speaks of the photo

#### Scenario: A party with one veteran
- **GIVEN** a client who heard Ramón's first two `chat` lines in an earlier run and a host who never met him
- **WHEN** each chats with him
- **THEN** the client hears the third line and the host the first

#### Scenario: Solo, a run given up
- **GIVEN** a 1-player offline profile whose player heard Ramón's first `chat` line and then gave the run up
- **WHEN** the next run's player chats with him
- **THEN** he says the second
