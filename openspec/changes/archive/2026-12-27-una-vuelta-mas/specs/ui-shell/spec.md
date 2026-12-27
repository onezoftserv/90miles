## ADDED Requirements

### Requirement: A friend's words are read whole or not drawn
What a teammate says SHALL be drawn only while the whole of it can be read: inside the view and clear of the HUD's windows, over them, under them or to a side. Until then nothing of it is drawn and nothing else makes room for it. A teammate's name with a window of the HUD over part of it SHALL go whole, with its strip. The local player's own words, and what the people of the island say, are always drawn. A resting player's mark SHALL go while they say something. Drawing only: nothing is sent.

#### Scenario: Papo behind the meters
- **GIVEN** a host and a client on one island, the client standing where the host's meters' window covers them
- **WHEN** the client's character says a line about the sun
- **THEN** the host sees no piece of it, and sees it whole if the client walks out before it ends

#### Scenario: Solo, at the dominoes table
- **GIVEN** exactly 1 player, offline, at the table with a companion, eyes open
- **WHEN** their character says a line
- **THEN** the tile over their head goes while the line is up and comes back when it ends

### Requirement: A player's own words come first
Where the lines teammates were already saying leave the local player's own line no place to be read whole, it SHALL take the place it would have without them, and theirs SHALL move clear of it or go until there is room, in the same picture. In any other case, and always for what the people of the island say, the older line stays and the newer one moves. With exactly 1 player, offline, nobody else's words are there to move.

#### Scenario: Four on a raft
- **GIVEN** a host and three teammates on one raft, two of whom are saying something
- **WHEN** the host's character says a line that would end under the crossing's bar
- **THEN** the host reads all of their own line, and no teammate's line is drawn over it

### Requirement: The words on the dark screen wait for the dark
Between two places, the day, the mile and the line under them SHALL not be drawn while the screen is less than seven tenths dark, neither on the way in nor on the way out. How long the screen is dark, and the line whole, does not change. The same with exactly 1 player, offline.

#### Scenario: Solo, landing
- **GIVEN** exactly 1 player, offline, whose raft reaches an island while they say a line
- **WHEN** the screen goes dark and comes back
- **THEN** in no picture do the day and its line stand over what the player says

### Requirement: The raft's window never covers the meters
The raft's window SHALL stand under the meters' window as tall as that window is in the same picture, also in the one where a row comes or goes. The same with exactly 1 player, offline.

#### Scenario: Solo, the first burn
- **GIVEN** exactly 1 player, offline, with a raft
- **WHEN** a new row comes to the meters' window
- **THEN** no picture shows the raft's window over it

## MODIFIED Requirements

### Requirement: Words from out of view
A quick-chat phrase said by a teammate ashore who is out of view, or whose bubble has no place to be read whole, SHALL show at the edge of the view for up to 4 s, with an arrow toward them. While their bubble can be read it is enough. Solo has no teammate and shows none.

#### Scenario: Help from far away
- **GIVEN** Papo is out of Yuni's view to the east
- **WHEN** he says "¡Ayuda!"
- **THEN** Yuni reads "Papo: ¡Ayuda!" at the east edge

#### Scenario: Help from behind the meters
- **GIVEN** Papo stands where Yuni's meters' window covers him
- **WHEN** he says "¡Ayuda!"
- **THEN** Yuni reads "Papo: ¡Ayuda!" at the edge of the view, clear of the window

### Requirement: A mark's words stay off what is being said
The words of a teammate's mark on a spot in view SHALL stand over the spot, else under it, else to one side, wherever they cover no bubble of the local player and no window of the HUD. They SHALL keep the side they have while nothing covers it.

#### Scenario: The player is talking
- **GIVEN** a teammate's mark on a coil of rope just behind the local player's bubble
- **WHEN** the mark is drawn
- **THEN** its words stand under the rope, and the bubble is read whole

#### Scenario: Somebody walks by
- **GIVEN** a teammate's mark whose words stand under a coil of rope because a name stood over it
- **WHEN** the name goes on
- **THEN** the words stay under the rope
