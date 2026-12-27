## ADDED Requirements

### Requirement: Windows La captura hides push no words
While La captura's scene has the HUD's windows put away, no bubble, name or plate SHALL move or hide for one of them. They keep clear of what the scene itself draws: its black bars and the window of whoever speaks. The same with exactly 1 player, offline.

#### Scenario: Solo, caught
- **GIVEN** exactly 1 player, offline, in La captura's scene, and a guard ashore under the place of the clock's window
- **WHEN** the guard says something
- **THEN** it is read whole, clear of the black bar over him and where the clock would have been

## MODIFIED Requirements

### Requirement: Words from out of view
A quick-chat phrase said by a teammate on the same island, or on the same crossing, SHALL show for up to 4 s on a plate with an arrow toward them when they are out of view, at the view's edge (or the free place nearest it), and when their bubble has no place to be read whole, at the free place nearest them, over no player and no name where there is such a place. The plate of a teammate in view SHALL stay where it is while nothing covers it, also after the bubble has ended; at the view's edge it follows their direction. It shows with a list, a trade or a sign open and in La captura's scene, clear of them, and not under a whole screen. While their bubble can be read it is enough. A player who watches a teammate is where that teammate is, and one who walks as a crab is where the crab is. When all go to another place together the phrase goes; when only one of the two does, with half of its time to come, the other's phrase goes to the notice row. Solo has no teammate and shows none.

#### Scenario: Help from far away
- **GIVEN** Papo is out of Yuni's view to the east
- **WHEN** he says "¡Ayuda!"
- **THEN** Yuni reads "Papo: ¡Ayuda!" at the east edge

#### Scenario: Help from behind the meters
- **GIVEN** Papo stands where Yuni's meters' window covers him
- **WHEN** he says "¡Ayuda!"
- **THEN** Yuni reads "Papo: ¡Ayuda!" for 4 s beside the window, with an arrow toward him

#### Scenario: A shark, and no room on the raft
- **GIVEN** a host and a client on one raft, with no room over, under or beside the client for a bubble
- **WHEN** the client says "¡Cuidao!"
- **THEN** the host reads it on a plate near them, and a third player who stayed ashore reads it in the notice row instead

#### Scenario: Watching the raft
- **GIVEN** a dead client left ashore who watches a teammate on a raft
- **WHEN** another rider says "¡Cuidao!" out of view
- **THEN** the client reads it at the view's edge, as the teammate they watch does

#### Scenario: Left on the sand
- **GIVEN** Papo ashore and out of view, who has just said "¡Espérate!"
- **WHEN** Yuni pushes off without him
- **THEN** she reads "Papo: ¡Espérate!" in the notice row

#### Scenario: Caught together
- **GIVEN** two captives in La captura's scene, one of them out of the framed view
- **WHEN** that one says "¡Ayuda!" from the wheel
- **THEN** the other reads it on a plate, clear of the black bars and the scene's window

#### Scenario: Solo, the quick-chat button
- **GIVEN** exactly 1 player, offline
- **WHEN** they hold the quick-chat button
- **THEN** no wheel opens, nothing is said and there is no plate

### Requirement: A friend's words are read whole or not drawn
What a teammate says SHALL be drawn only while the whole of it can be read: inside the view and clear of the HUD's windows, over them, under them or to a side. Until then nothing of it is drawn and nothing else makes room for it. Its time runs meanwhile: a line that found no room before it ended is not said again. A line is remembered as read once it has been drawn long enough to be understood. What a dead teammate's crab says is that teammate's. A teammate's name with a window of the HUD over part of it SHALL go whole, with its strip. The local player's own words, and what the people of the island say, are always drawn. A resting player's mark SHALL go while they say something. Drawing only: nothing is sent.

#### Scenario: Papo behind the meters
- **GIVEN** a host and a client on one island, the client standing where the host's meters' window covers them
- **WHEN** the client's character says a line about the sun
- **THEN** the host sees no piece of it, and sees it whole if the client walks out before it ends

#### Scenario: Papo's crab behind the meters
- **GIVEN** a dead client whose crab walks behind the host's meters' window
- **WHEN** the crab tells a joke
- **THEN** the host sees no piece of it

#### Scenario: A friend talking in their sleep
- **GIVEN** a host who is up and a client taking a siesta in view
- **WHEN** the client's character says a line
- **THEN** the host reads the line over them with no "z z" under it, and the "z z" comes back when it ends

#### Scenario: Solo, at the dominoes table
- **GIVEN** exactly 1 player, offline, at the table with a companion, eyes open
- **WHEN** their character says a line
- **THEN** the tile over their head goes while the line is up and comes back when it ends

### Requirement: A player's own words come first
Where the lines teammates were already saying leave the local player's own line no place to be read whole, it SHALL take the place it would have without them, and theirs SHALL move clear of it or go until there is room, in the same picture. A phrase a teammate chose from the wheel, and what the people of the island say, SHALL keep their place against it. In any other case the older line stays and the newer one moves. With exactly 1 player, offline, nobody else's words are there to move.

#### Scenario: Four on a raft
- **GIVEN** a host and three teammates on one raft, two of whom are saying something
- **WHEN** the host's character says a line that would end under the crossing's bar
- **THEN** the host reads all of their own line, and no teammate's line is drawn over it

#### Scenario: A shark and a sunburn
- **GIVEN** a teammate who has just said "¡Cuidao!" in the only place there is
- **WHEN** the host's character says a line about the sun
- **THEN** "¡Cuidao!" stays where it is

### Requirement: Telling the last tide
On an island that floods (weather-daynight "The last tide") this peer's own player SHALL say on landing that the tide is rising and to get to the raft, and at each step the step's line, once (the notice row when they cannot speak). At the last step a player whose raft the water floated off with them aboard SHALL say a line for it instead, on the bank and on the buoy: they are aboard and it is time to row, with no choice between the raft and the water. A step under a screen or in the dark breaks its wave then and is told after it, as the tide then stands. The weather window counts the time the ground has left, with the step's hint, or with "Marea" alone where the hint and the time would reach under the teammates' window; the tide mark lights a pip per step to come. A step that comes when this peer's player has already left the island is told to nobody: no line and no wave; the last step, which floats a loose raft off with them, is told. The norte says nothing there. The same with exactly 1 player, offline.

#### Scenario: Solo hears the tide rise
- **GIVEN** a solo player on a final bar
- **WHEN** the first step floods ring 1
- **THEN** the player's bubble says the first step's line once, the weather window reads "Sube la marea 3:00" and the tide mark lights two pips

#### Scenario: Four on the bar
- **GIVEN** a host and three clients on a final bar, their windows of teammates on show
- **WHEN** the first step floods ring 1
- **THEN** each of them reads "Marea" with all the numbers of the time that is left, clear of the teammates' window

#### Scenario: The norte keeps quiet on the bar
- **GIVEN** a solo player on a final bar whose norte level rises to 1
- **WHEN** the HUD reads it
- **THEN** no norte line is said

#### Scenario: Solo knows from the landing
- **GIVEN** one offline player landing on the bar or on the buoy
- **WHEN** the picture clears
- **THEN** they say that the tide (or the swell) is rising and to get to the raft (whatever state it is in: the goal row says what it needs, if anything), and the weather window reads "Marea" with the minutes and seconds left of the six

#### Scenario: A step behind the inventory
- **GIVEN** one offline player with the inventory open when a step comes
- **WHEN** they close it
- **THEN** the splash was heard as the step came, and they say its line now, once

#### Scenario: Solo already at sea
- **GIVEN** a solo player who left the bar on the raft after its first step
- **WHEN** the second step takes more of the sand
- **THEN** the player says nothing about it

#### Scenario: Solo, the raft floats off with them
- **GIVEN** a solo player on a final bar whose raft is not yet launched
- **WHEN** the last step takes the sand and the raft floats off with them aboard
- **THEN** they say that the bank is closed and they are aboard, and to row, and not that it is the raft or the water
