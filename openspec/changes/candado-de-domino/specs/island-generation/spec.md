# Spec Delta

## ADDED Requirements

### Requirement: The domino lock
On each island the box table names, the host SHALL stand one locked box on a free dry cell a player can walk to, at least the table's distance from the landing, and one clue on a free cell within the table's range of the box, both picked from the run seed. The lock's code is the table's number of domino faces (blank to six), rolled on the host from the run seed and the island's number; the code SHALL never be sent to a client. The clue is a note read in the sign-note window that names the code's faces in order, as words, in Spanish and English. Every peer, and a peer that joins later, sees the box, the clue and whether the box is open. The same seed gives the same box, clue and code.

#### Scenario: Solo finds the box and its clue
- **GIVEN** one offline player on island 4 of a seeded run
- **WHEN** the island has loaded
- **THEN** a closed box stands at least 6 tiles from the landing and a note stands 3 to 8 tiles from the box whose text names three faces

#### Scenario: No box elsewhere
- **GIVEN** an island the table does not name
- **WHEN** it loads
- **THEN** it has no box and no clue

### Requirement: Trying the lock
A tap on a closed box SHALL open the dial panel for the player who tapped. Setting the dials is an intent: the host checks that the player is alive, standing and within the table's reach, that the guess has the lock's shape and that the player's last try was at least the table's gap ago, then scores it and answers that player alone with how many faces are in place and how many are in the code but out of place. A guess equal to the code SHALL open the box on every peer and make no noise. One offline player opens it alone, with the clue or from the scores.

#### Scenario: Solo dials what the note says
- **GIVEN** one offline player who read the clue
- **WHEN** they set the three faces it names
- **THEN** the box is open, its contents lie at it and no noise was made

#### Scenario: A wrong try is scored
- **GIVEN** a code of the one, the two and the three
- **WHEN** a player tries the one, the three and the six
- **THEN** they are told 1 in place and 1 out of place, and the box stays shut

#### Scenario: A client's try
- **GIVEN** a host and a client by the box
- **WHEN** the client sets the right code
- **THEN** the host opens the box and both peers see it open

#### Scenario: From out of reach
- **GIVEN** a player 6 tiles from the box
- **WHEN** their peer sends a try
- **THEN** the host ignores it

### Requirement: Forcing the lock
A player holding a tool the tool-verb table lets force the lock (pliers, 8 s; a machete, 10 s) SHALL be offered that hold on a closed box instead of the tap, worded as loud. While the hold runs the host SHALL make a noise at the box of the table's radius every `force_noise_every_s` seconds, which patrols hear by the existing noise trigger. Letting go opens nothing; the noises already made stand. The finished hold opens the box, spends the tool's wear and drops the same contents the code would have. A lone player forces it by the same rule.

#### Scenario: Solo forces it with pliers
- **GIVEN** one offline player holding pliers at the closed box
- **WHEN** they hold interact for 8 s
- **THEN** the box is shut at 7.9 s and open at 8 s, at least 3 noises of 10 tiles were made at it, and the pliers have one use less

#### Scenario: Letting go
- **GIVEN** the same player 4 s into the hold
- **WHEN** they let go
- **THEN** the box is shut and the noises made so far were made

### Requirement: What the box holds
The contents of a box SHALL come from the box table: the table's number of picks, each drawn by weight from its entries (an item id and a count) with a generator seeded from the run seed and the island's number, skipping ids the game does not have. The host drops them as pick-ups at the box when it opens, once per run, however it was opened. Changing the contents SHALL need no code change.

#### Scenario: The same seed, the same contents
- **GIVEN** two runs of the same seed
- **WHEN** island 4's box is opened in each
- **THEN** the same 3 picks lie at the box

#### Scenario: Opened once
- **GIVEN** an open box
- **WHEN** a player interacts with it or the island is loaded again
- **THEN** nothing more is dropped
