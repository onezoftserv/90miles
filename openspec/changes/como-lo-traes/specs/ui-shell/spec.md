## MODIFIED Requirements

### Requirement: The look of a teammate's name over their head
While a teammate's name shows over their head ("HUD layout"), it SHALL be in the colour of their square in the crew list, lightened to read over the ground and the sea, with the game's dark line around every letter. While their health is not full, the health strip under it SHALL be a framed bar 18 px wide with 2 px of health in it: green, orange from the step where the Salud row warns (50 or less) and red from its alert step (25 or less). Any health at all SHALL show at least 1 px. Neither the night nor the weather SHALL dim them. The strip SHALL end on the head's anchor and cover no hair. No name SHALL cover another: with friends side by side, whoever stands nearest the viewer keeps their name in its place and the others' go up a row at a time, each strip still on its own head. No strip SHALL lie on a name either: the name it would lie on, the nearest one's too, goes up the few pixels that clear it. No edge of the picture SHALL cut a name: at its sides the name steps aside while whoever has it is in the picture, at most half its own width, so it goes out with them; at its top and bottom a name that is cut is not drawn, and the strip stays. A solo player sees no name over anybody.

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

## ADDED Requirements

### Requirement: A window at the top never cuts the word beside a bar
While a note at the top or an open paper lies on the word beside a row of the meters window, that word SHALL not be drawn, and it SHALL come back once the note or the paper has gone if it is still true. Words on the rows that nothing covers stay. Solo the same.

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
