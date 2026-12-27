## ADDED Requirements

### Requirement: The raft that brought them is no more
The first time in a run that the party reaches an island and the raft that brought it broke up at sea, or came ashore and the landing took it apart, each living player's libreta SHALL write that as the island's line, from a pool of its own (`wrecked`, at least three lines). Only a new death goes before it. The cay's own line, if it was never read, waits for another visit. Solo the same.

#### Scenario: Solo, ashore without a raft
- **GIVEN** exactly one player, offline, whose raft broke up on the way to a cay they had never seen
- **WHEN** they come ashore
- **THEN** the day's page tells of the raft, and the next island's tells of the island

### Requirement: Whoever was pulled aboard gets off
When the party lands from a crossing on which somebody pulled the castaway aboard, each living player's libreta SHALL note that he got off, once a run, in the way that player has read least of at least two. Not when the raft broke up or the cutter took it. Every peer knows whom a crossing helped from the crossing's result.

#### Scenario: Solo, a castaway brought ashore
- **GIVEN** exactly one player, offline, who pulled the castaway aboard
- **WHEN** the raft lands on the next island
- **THEN** the libreta writes the island's line and, after it, that the castaway went on his way

### Requirement: The book at the end is no list of walls
The first painted slogan a player reads in a run SHALL have a page of its own in the libreta. Every other SHALL be kept in fewer words, where the player can look it up during the run, and be left out of the book at the end and of the page the sea sends back.

#### Scenario: Solo, five slogans and a landing
- **GIVEN** exactly one player, offline, who read five slogans on an island and then landed
- **WHEN** the book at the end is read
- **THEN** one page is about a painted wall

## MODIFIED Requirements

### Requirement: Runs talk to each other
When a run ends, by death or by landing, the last line of that player's libreta (the line written on land after a landing) SHALL be saved, in both languages, in `user://perfil.cfg`: a versioned file that holds nothing else and never a name. A run that wrote no line keeps the line before it. A missing, broken or newer-version file reads as empty. On the next run the sandbar, in each of its variants and however it is dressed, SHALL hold a second sign two cells east of the hut note, reading in the sign note "Una hoja de libreta que devolvió la mar, todavía mojá:" and that line in quotation marks, since the line speaks of a cay further on; what the line itself quotes takes the inner marks (“ ” in Spanish, ' in English); before any run has left one it shows a default line. Each peer shows its own profile's line. Tests SHALL use a scratch path (the profile sits beside the settings file the shell is given), never the real file.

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

#### Scenario: Solo, a line about another cay
- GIVEN a 1-player offline run whose last line speaks of the watch post on the coast cay
- WHEN the next run starts on the sandbar
- THEN the note says the sea sent the page back, and the line under it is the watch post's
