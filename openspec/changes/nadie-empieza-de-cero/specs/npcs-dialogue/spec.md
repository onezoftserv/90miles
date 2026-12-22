## ADDED Requirements

### Requirement: Nobody starts over
The profile SHALL keep the ids of the last 600 lines that people and companions said to its player in finished runs, each once, the last heard at the end. They SHALL reach the host with the player's keepsakes, bounded there and taken once a run, and each player SHALL be talked to by their own past. A state whose pick is `CYCLE` SHALL give a player first the lines they have not heard in the runs before, in file order, and then the ones heard longest ago; a player with nothing behind them hears the list in file order. Among the entries of one state that hold with the same priority and the same conditions, the one whose first line the player has not heard, or heard longest ago, SHALL play. Priority and conditions SHALL decide first: a line that answers this run is never held back because it was heard. It chooses words only. Solo: the same with exactly 1 player, offline.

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

## MODIFIED Requirements

### Requirement: Talk order
Per player and per run, a standing NPC's talks SHALL play, from the NPC's `DialogueData`: on the first talk, every line of `greet` in order, then every line of `<quest>_offer` (or of `<quest>_met_after` when the party has already done the favour); on a later talk, one line of `chat` followed by one closing line, from `<quest>_active` while the favour is open and from `<quest>_after` once it is done. A state whose pick is `CYCLE` gives each player its lines one per talk, in file order for a player who has heard none of them in an earlier run ("Nobody starts over"), and starts again after the last. Ramón's first talk SHALL be 5 to 7 lines that say who he is, that half the traps are his, that he asks about a blue raft with a boy who left three years ago, and that he expects no answer; his `chat` SHALL hold 6 or more lines. He SHALL never name a real person, a brand or a song, never name his son, and never say a year in digits; he may laugh at himself and at the sea while he asks, never at the boy ("Reírse de to'"). Of a talk, a run leaves only who was met ("NPC memory") and which lines were heard; favours, trust and answers start anew.

#### Scenario: Solo, first meeting then rotation
- **GIVEN** a 1-player offline run on island 3, the profile's first
- **WHEN** the player talks to Ramón nine times without driftwood
- **THEN** the first talk plays `greet` then `ramon_la_nasa_offer` (7 lines), talks 2 to 8 each play a different `chat` line and a closing line, and talk 9 plays the first `chat` line again

#### Scenario: Solo, a new run
- **GIVEN** a 1-player offline run in which Ramón was met and helped
- **WHEN** the player starts a new run and reaches island 3
- **THEN** he greets them as a face he knows and the favour is open again

#### Scenario: Two players rotate apart
- **GIVEN** two players who have both met Ramón in this run for the first time (with 1 player there is one rotation)
- **WHEN** the first talks twice and then the second talks once
- **THEN** the second hears the first `chat` line
