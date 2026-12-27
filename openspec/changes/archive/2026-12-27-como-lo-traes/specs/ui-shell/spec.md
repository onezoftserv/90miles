## MODIFIED Requirements

### Requirement: The look of a teammate's name over their head
While a teammate's name shows over their head ("HUD layout"), it SHALL be in the colour of their square in the crew list, lightened to read over the ground and the sea, with the game's dark line around every letter. While their health is not full, the health strip under it SHALL be a framed bar 18 px wide with 2 px of health in it: green, orange from the step where the Salud row warns (50 or less) and red from its alert step (25 or less). Any health at all SHALL show at least 1 px. Neither the night nor the weather SHALL dim them. The strip SHALL end on the head's anchor and cover no hair. No name SHALL cover another: with friends side by side, whoever stands nearest the viewer keeps their name in its place and the others' go up a row at a time, each strip still on its own head. No strip SHALL lie on a name either: the name it would lie on, the nearest one's too, goes up the few pixels that clear it. No edge of the picture SHALL cut a name: at its sides the name steps aside while whoever has it is in the picture, at most half its own width, so it goes out with them, the longest name as well as the shortest; at its top and bottom a name that is cut is not drawn, and the strip stays. A solo player sees no name over anybody.

#### Scenario: A hurt friend in the rain
- **GIVEN** two players on bright sand in a squall, one of them with 12 health
- **WHEN** the other looks at them
- **THEN** the name reads in that friend's colour with a dark line round it, and the strip under it shows 2 px of red

#### Scenario: Three friends round a fire
- **GIVEN** four players, three of them hurt and a tile and a half apart
- **WHEN** the fourth looks at them
- **THEN** the three names stand one over another, every letter seen, and each strip stays over its own head

#### Scenario: One player offline
- **GIVEN** a run with exactly 1 player
- **WHEN** they are hurt
- **THEN** no name or strip shows over their head; their health is the Salud row

#### Scenario: Two hurt friends on one spot
- **GIVEN** two hurt teammates, one a few pixels behind the other
- **WHEN** the local player looks at them
- **THEN** both names are read whole, and neither strip lies on a letter

#### Scenario: A hurt friend at the edge
- **GIVEN** a hurt teammate standing 6 px from the left edge of the local player's picture
- **WHEN** their name shows
- **THEN** all of it is inside the picture, over them, and it goes out of the picture with them when they walk on

#### Scenario: A friend below the picture
- **GIVEN** a hurt teammate whose name would show only its first row of pixels over the bottom edge
- **WHEN** the picture is drawn
- **THEN** no part of the name is drawn

### Requirement: Words from out of view
A quick-chat phrase said by a teammate on the same island, or on the same crossing, SHALL show for up to 4 s on a plate with an arrow toward them when they are out of view, at the view's edge (or the free place nearest it), and when their bubble has no place to be read whole, at the free place nearest them, over no player and no name where there is such a place. The plate of a teammate in view SHALL stay where it is while nothing covers it, also after the bubble has ended; at the view's edge it follows their direction. It shows with a list, a trade or a sign open, clear of them, and not under a whole screen. While their bubble can be read it is enough. A player who watches a teammate is where that teammate is, and one who walks as a crab is where the crab is. A phrase belongs to the place it was said in: an island, one crossing, or La captura's scene. When reader and speaker go on to another together, the phrase goes in that same frame; when only one of the two does, with half of its time to come, the other's phrase goes to the notice row. In La captura's scene every player is held out of play and none is drawn, so whatever any of them says, the reader too, SHALL be read for its 4 s on a plate with no arrow, over the window of whoever speaks in the scene, one above another; also when the scene stands before the open sea. Solo has no teammate and shows none.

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
- **GIVEN** two captives in La captura's scene, ashore or after a cutter's ram
- **WHEN** one of them says "¡Ayuda!" from the wheel
- **THEN** both read it on a plate over the scene's window, clear of it and of the black bars, and it goes when the scene ends

#### Scenario: Said on the beach, not at sea
- **GIVEN** a friend's "¡Espérate!" on a plate beside the reader's meters
- **WHEN** the raft is launched with both aboard before its 4 s are up
- **THEN** the plate goes with the beach, and nothing of it is read at sea or in the notice row

#### Scenario: Solo, the quick-chat button
- **GIVEN** exactly 1 player, offline
- **WHEN** they hold the quick-chat button
- **THEN** no wheel opens, nothing is said and there is no plate

### Requirement: Windows La captura hides push no words
While La captura's scene has the HUD's windows put away, no bubble, name or plate SHALL move or hide for one of them. They keep clear of what the scene itself draws: its black bars and the window of whoever speaks. The same with exactly 1 player, offline.

#### Scenario: Solo, caught
- **GIVEN** exactly 1 player, offline, in La captura's scene, and a guard ashore under the place of the clock's window
- **WHEN** the guard says something
- **THEN** it is read whole, clear of the black bar over him and where the clock would have been

## ADDED Requirements

### Requirement: A window at the top never cuts the word beside a bar
While a note at the top or an open paper lies on the word beside a row of the meters window, that word SHALL not be drawn, and it SHALL come back once the note or the paper has gone if it is still true. A page of the libreta that waits, not drawn, for a list to close lies on nothing. Words on the rows that nothing covers stay. Solo the same.

#### Scenario: Solo, a long note with large letters
- **GIVEN** one offline player with large letters, sitting by company that lifts their spirits, "company" beside the Morale bar
- **WHEN** a note of two or three lines comes up at the top and reaches over the end of that word
- **THEN** no part of the word shows while the note is up, and it reads whole after

### Requirement: The first row has the focus, and a frame round a tick box stands off it
Ajustes SHALL open with its first row focused, from the title and inside a run, for a solo player and in co-op alike. The sun-yellow frame round a row that begins with a tick box SHALL leave clear pixels between the frame and the box, on every screen that has one.

#### Scenario: Solo, Ajustes from the pause menu
- **GIVEN** one offline player in a run who opens Ajustes by keyboard
- **WHEN** the window shows
- **THEN** the language row, its first, has the focus, and Down goes through every other row in order

#### Scenario: A tick box with the focus
- **WHEN** the focus comes to "Pantalla completa (F11)"
- **THEN** the frame goes round the box and its words and touches neither

### Requirement: Signs at the edge make room for the prompt
The signs that stand at the view's edge (the smoke inland, the rag on its pole, the arrows toward teammates) SHALL keep clear of the prompt, as they do of the HUD's windows and of what is being said: over a raft it stands as high as the signs along the top. The same with exactly 1 player, offline.

#### Scenario: Solo, smoke to the north
- **GIVEN** one offline player beside the raft, whose prompt stands over the raft, and somebody's smoke at the top of the view above it
- **WHEN** both show
- **THEN** the smoke stands beside the prompt, and every word of the prompt is read
