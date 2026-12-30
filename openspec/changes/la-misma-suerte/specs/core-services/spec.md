## ADDED Requirements

### Requirement: Loose rolls belong to the run
A roll made on the host by something a player or a thing does in a run SHALL come from the run's number, the island's place in the journey, the seat of the player who did it (none for a trap at dawn, a fish trap or the secret cay's chest), what was done, and how many times that seat had done it on that island, and from nothing else. No chance changes. With exactly 1 player, offline, the seat is 0.

#### Scenario: Solo, two trips with one number
- **GIVEN** two runs of one offline player with run number 7, on the sandbar
- **WHEN** in the first they cast the net ten times, and in the second they eat a raw fish, cast ten times and strike with a spear in between
- **THEN** the ten casts bring the same fish in both

#### Scenario: Two at one beach
- **GIVEN** a host in seat 0 and a client in seat 1
- **WHEN** each casts for the first time on the same island
- **THEN** each has a roll of their own, and a third player's cast changes neither

### Requirement: The loose rolls of what a player does
These SHALL be loose rolls of the run: the cast of a net, the strike of a spear and the bite on a line; the chance of an effect and which of several outcomes a thing has; each second in which a held player pulls to get out (a second held still rolls nothing); and the hand of whoever chose none in rock, paper, scissors. The same holds with exactly 1 player.

#### Scenario: Solo, another number
- **GIVEN** one offline player who casts ten times on the sandbar of 200 different run numbers
- **WHEN** the fish are counted
- **THEN** they are as many as the net's weights say, within 3 in a hundred

### Requirement: The loose rolls of what a thing does
These SHALL be loose rolls of the run too: a snare, a net set as a trap and a fish trap at dawn; the bird that takes a fish; which sky a seat's first lesson on an island opens on, each later one being the next; the gift of an encounter at sea (from the crossing's own number); the page of a text that has several; and the note in the chest. The same holds with exactly 1 player.

#### Scenario: Solo, the snare's dawn
- **GIVEN** two runs of one offline player with run number 7, who sets a snare at the same place on the sandbar
- **WHEN** dawn comes in both
- **THEN** the snare has caught the same in both

### Requirement: The counts are kept with the run
How many times each act has been done SHALL be kept with the run as it reached the island, so a run gone on with gives the same answers again. The same holds with exactly 1 player.

#### Scenario: Solo, quitting is not a second roll
- **GIVEN** one offline player on island 2 whose third cast there came up empty, who saves, leaves and goes on
- **WHEN** they cast three times
- **THEN** the third comes up empty again

### Requirement: No roll without a seed
The project's checks SHALL fail when a script of the game asks the machine's own dice, or makes a die and gives it no seed, unless that script is on a list that says why: what is only drawn, heard or read, the choice of the run's number itself, the port a friend's door tries, and what has no run number to ask, as a test or a dev scene. Neither the game nor its bots SHALL seed the machine's own dice. The rule is the same with 1 player.

#### Scenario: Somebody forgets
- **GIVEN** a new creature whose script calls `randf()`
- **WHEN** the unit tests run
- **THEN** they fail and name the file and the line
