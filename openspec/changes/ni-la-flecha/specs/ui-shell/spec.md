## MODIFIED Requirements

### Requirement: Raft-site arrow
While the current island's raft site or built raft has its centre outside the view, the local player's HUD SHALL draw one small arrow pointing at it, where the line from the view's centre to the site crosses the frame (8,96) to (632,300), which keeps it off the HUD's windows, the horizon band and the bottom band. It points at the level's site by its name, never at another build site or anything secret. While the objective row sends the player under a roof against the hurricane, the arrow points at that roof instead, by the same rules. While the goal is another way off, it points at that carrier instead, by the same rules. It and its small picture ("Which arrow is which") SHALL lie on no name over a friend's head: they step along the edge they are on to the nearest place that is clear, and stay where they were where there is none. Solo, it points from the player's own view, and there is no name to step off.

#### Scenario: A solo player walks off
- **GIVEN** a solo run, offline, with exactly 1 player on the sandbar
- **WHEN** the player walks until the raft site is out of view to the west
- **THEN** an arrow on the frame's left edge points west at the site, and it goes away when the site comes back into view

#### Scenario: The arrow keeps off the windows
- **GIVEN** a solo player, offline, whose raft site lies far to the north-west, out of view
- **WHEN** the arrow is drawn
- **THEN** its rectangle lies inside (8,96) to (632,300) and overlaps none of the HUD's windows

#### Scenario: A client's arrow
- **GIVEN** a host and a client on the sandbar, the client's player standing where the raft site is out of view
- **WHEN** the client's HUD is drawn
- **THEN** the client's arrow points at the site from the client's own view, and the host's HUD shows no arrow while the site is in the host's view

#### Scenario: Solo, the hurricane is a minute away
- **GIVEN** a solo player, offline, in the open on the storm key, with the objective row reading "Busca techo al sureste" and the raft site out of view to the north
- **WHEN** the HUD is drawn
- **THEN** the arrow points at the roof in the south-east, and at the raft again once the hurricane has passed

#### Scenario: A hurt friend stands where the arrow is
- **GIVEN** two players, the raft off the top of the first one's picture and the other one hurt, standing just under that edge between the first and the raft
- **WHEN** their name shows over their head
- **THEN** the arrow and the picture of the raft stand beside the name on the same edge, and every letter is read

### Requirement: Teammate pointers keep clear and hide
A teammate pointer and a downed teammate's name SHALL never cover a HUD window, the raft-site arrow, another pointer or another name: a pointer whose place is taken moves along its edge of the frame to the nearest clear place within the tuning's steps, downed teammates first, and is not drawn where there is none; a name with no clear place is left out. The name over the head of a friend who is in the picture is kept clear in the same way: no name of a pointer is written on it, and a pointer steps off it, or to where its own name does, to the nearest place there is for both. With no such place the pointer stays where it was, and says the first letter or nothing. No pointer is drawn for a teammate who is in view, dead, on a crossing or not drawn in the world, and none at all while the local player is at sea or the crafting list, a sign note or a full screen is up. Solo, nothing is drawn in any of these cases.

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

#### Scenario: Somebody falls beyond a hurt friend
- **GIVEN** three players, one of them hurt and standing 50 px in from the right edge of the local player's picture
- **WHEN** the third goes down far to the east at the same height
- **THEN** their red arrow stands a step up or down the edge, with their name beside it, and both names are read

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
- **THEN** all of it is inside the picture, over them, and it is gone once they have walked past the edge, where their arrow is (with their name, where there is another friend to take them for: "Whose arrow it is")

#### Scenario: A friend below the picture
- **GIVEN** a hurt teammate whose name would show only its first row of pixels over the bottom edge
- **WHEN** the picture is drawn
- **THEN** no part of the name is drawn
