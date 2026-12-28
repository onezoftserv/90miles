## MODIFIED Requirements

### Requirement: The look of a teammate's name over their head
While a teammate's name shows over their head ("HUD layout"), it SHALL be in the colour of their square in the crew list, lightened to read over the ground and the sea, with the game's dark line around every letter. While their health is not full, the health strip under it SHALL be a framed bar 18 px wide with 2 px of health in it: green, orange from the step where the Salud row warns (50 or less) and red from its alert step (25 or less). Any health at all SHALL show at least 1 px. Neither the night nor the weather SHALL dim them. The strip SHALL end on the head's anchor and cover no hair. No name SHALL cover another: with friends side by side, whoever stands nearest the viewer keeps their name in its place and the others' go up a row at a time, each strip still on its own head. No strip SHALL lie on a name either: the name it would lie on, the nearest one's too, goes up the few pixels that clear it. No edge of the picture SHALL cut a name: at its sides the name steps aside while whoever has it is in the picture, at most half its own width, the longest name as well as the shortest; a name that an edge would cut all the same, at the top, at the bottom or at the side of a friend who has walked past it, is not drawn, and the strip stays. A solo player sees no name over anybody.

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
- **THEN** all of it is inside the picture, over them, and it is gone once they have walked past the edge, where their arrow has it

#### Scenario: A friend below the picture
- **GIVEN** a hurt teammate whose name would show only its first row of pixels over the bottom edge
- **WHEN** the picture is drawn
- **THEN** no part of the name is drawn

### Requirement: Teammate pointers keep clear and hide
A teammate pointer and a downed teammate's name SHALL never cover a HUD window, the raft-site arrow, another pointer or another name: a pointer whose place is taken moves along its edge of the frame to the nearest clear place within the tuning's steps, downed teammates first, and is not drawn where there is none; a name with no clear place is left out. The name over the head of a friend who is in the picture is kept clear in the same way: no name of a pointer is written on it, and a pointer steps off it where there is a place to, and stays where it was where there is none. No pointer is drawn for a teammate who is in view, dead, on a crossing or not drawn in the world, and none at all while the local player is at sea or the crafting list, a sign note or a full screen is up. Solo, nothing is drawn in any of these cases.

#### Scenario: The raft site and a teammate in the same direction
- **GIVEN** a host whose teammate and raft site are both out of view at the same point
- **WHEN** the HUD refreshes
- **THEN** both arrows show and their rects do not touch, and neither touches a HUD window

#### Scenario: Under a list or a screen
- **GIVEN** a pointer on show
- **WHEN** the crafting list opens, or a full screen shows
- **THEN** no pointer is drawn, and it returns when that closes

#### Scenario: A dead teammate
- **GIVEN** a downed teammate out of view with a pointer
- **WHEN** they die
- **THEN** their pointer goes

#### Scenario: A friend at the edge and another beyond it
- **GIVEN** three players, one of them hurt and standing at the right edge of the local player's picture, and another far to the east at the same height
- **WHEN** the arrow at the edge says whose it is
- **THEN** neither the arrow nor its name lies on the name over the hurt friend's head

### Requirement: One sign gives way whole
Where two signs of the HUD meet, one of them SHALL go whole or stand clear, and none is cut in two. Under a paper (a sign's note, a page of the libreta, the night sky) the tide mark, the compass and the journey's row go while they would be cut. Under a window open over the left side (the crafting list, a trade, a set piece, a raft's locker) the raft's chip and a companion's badge go in the same way, and the places of the others stay. A friend's name and strip go under the prompt, under the plate of what somebody points at and under the window of what somebody calls out. The plate takes a side clear of windows, bubbles and the prompt, and of the friends' names and this player's own figure where there is such a side. A bubble keeps clear of the dominoes' window.

#### Scenario: Solo, the night sky
- **GIVEN** exactly 1 player, offline, ashore with the broken compass
- **WHEN** they look at the sky with the charts
- **THEN** the journey's row, the tide mark and the compass show no half over the window, and are back when it closes

#### Scenario: A name under the prompt
- **GIVEN** two players, one of them hurt, side by side at a sign
- **WHEN** the prompt of the sign covers the name of the hurt one
- **THEN** the name and its strip are not drawn, and come back as the prompt goes

#### Scenario: A name under a call
- **GIVEN** two players ashore, one of them hurt and standing behind somebody who calls out
- **WHEN** the window of the call covers the name of the hurt one
- **THEN** the name and its strip are not drawn, and come back as the window goes

#### Scenario: Alone
- **GIVEN** exactly 1 player
- **THEN** there are no names, plates or strips of friends to give way
