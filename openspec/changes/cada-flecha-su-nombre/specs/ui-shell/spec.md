## MODIFIED Requirements

### Requirement: Raft-site arrow
While the current island's raft site or built raft has its centre outside the view, the local player's HUD SHALL draw one small arrow pointing at it, where the line from the view's centre to the site crosses the frame (8,96) to (632,300), which keeps it off the HUD's windows, the horizon band and the bottom band. It points at the level's site by its name, never at another build site or anything secret. While the objective row sends the player under a roof against the hurricane, the arrow points at that roof instead, by the same rules. While the goal is another way off, it points at that carrier instead, by the same rules. It and its small picture ("Which arrow is which") SHALL lie on no name over a friend's head: they step along the edge they are on, six steps each way at the most, to the nearest place where both are clear, of the strips of health under those names too while there is one. With no such place the arrow stays where it was, without its picture. Solo, it points from the player's own view, and there is no name to step off.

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

#### Scenario: A name in the corner
- **GIVEN** two players, and the other one's name over the arrow to the raft at a corner of the first one's picture
- **WHEN** there is a clear place for the arrow and for its picture a few steps along the edge
- **THEN** both are there, and every letter of the name is read

### Requirement: Which arrow is which
The arrow to the raft's site, or to the raft, SHALL carry the raft's small picture beside it, on its inner side and inside the edge the arrows keep to; the arrow to a roof, or to another way off that the goal is about, carries the flag of the goal's row. The arrow that stands over a roof in view carries none. Where a window of the HUD, somebody's words or a friend's name with no clear place beside it are in the picture's way, the arrow goes without it. While the site's arrow has no picture, for that or because it stands over a roof in view, a lone friend's arrow says the start of their name. The false arrow of somebody who sees things carries what the real one would, and nothing where the real one would have nothing. While a teammate is down, the arrow to them SHALL stay at its large size for as long as they are down when "Reducir destellos" stops its blinking; without it, as before, it blinks. With exactly 1 player, offline, there is only the raft's.

#### Scenario: One friend and the raft, both out of view
- **GIVEN** two players on an island, the raft and the friend out of the first one's view
- **WHEN** the two arrows show
- **THEN** the raft's has the picture of a raft beside it and the friend's has none

#### Scenario: The roof and the friend
- **GIVEN** two players with the hurricane near, the goal's roof and the friend both out of the first one's view
- **WHEN** the two arrows show
- **THEN** the roof's has the goal's flag beside it and the friend's has none

#### Scenario: The roof in view and the friend out of it
- **GIVEN** two players on their feet with the hurricane near, the goal's roof in the first one's view and the friend out of it
- **WHEN** the two arrows show
- **THEN** the roof's has no picture and the friend's says the start of their name

#### Scenario: Words where the picture goes
- **GIVEN** a solo player who sees things, with a bubble where the picture of an arrow would be
- **WHEN** the true arrow or the false one points there
- **THEN** neither has a picture

#### Scenario: Somebody falls, with fewer flashes
- **GIVEN** three players, "Reducir destellos" on for one of them, and both friends out of their view
- **WHEN** one friend has been down for 20 s
- **THEN** that friend's arrow is still twice the size of the other's, and neither blinks

### Requirement: Los aparecidos
While the local player is hallucinating, alive, not downed and no screen is over the run, their client SHALL draw at most one phantom at a time, chosen by a pure function of the run seed, that player's peer id and the clock (8 s slots, about 6 in 10 holding one): a still person in three pale tones at the edge of the view, seen through and with legs that come apart above the ground, or a dark head and shoulders if that spot is water (3 to 6 s, fading in and out), the same person each time that slot is asked for; the raft-site arrow flickering where the real arrow would sit, off a friend's name and away under a window, a list or at sea as the real one ("Raft-site arrow"), and off whatever else stands at that edge (the friends' arrows and their names, the smoke, the rag), or not there with no place clear of them; where the real one points the same way it lies on that one, and nothing more is seen (0.8 to 1.6 s); or a patrol chip's outline blinking on the horizon band (0.8 to 1.6 s). A figure SHALL fade away when the player comes within 72 px of where it stands and not return in its slot, and every phantom goes when the player stops hallucinating. Phantoms are never sent to any peer, never added to the run's scene, and nothing in the simulation reads them: no meter, position, inventory, creature or patrol changes because one was shown or dispelled. They are never a pick-up, a named person, a voice with words or a count of anything. With "Reducir destellos" on, the false marks do not blink. One offline player sees them by the same rules.

#### Scenario: Solo figure
- **GIVEN** one offline player with morale 10 in a run whose schedule holds a figure in some slot
- **WHEN** the clock reaches that figure's start
- **THEN** it stands at the player's position plus the slot's offset, fades in to full within 1 s, and is gone after its end

#### Scenario: Walking up to it
- **GIVEN** the same figure at full
- **WHEN** the player moves to 71 px from it
- **THEN** it fades out within 1 s, does not come back in that slot, and the player's morale has not changed

#### Scenario: Ánimo recovers
- **GIVEN** a solo player with morale 15 looking at a figure
- **WHEN** they light two fires
- **THEN** after the second they are not hallucinating and the figure fades away

#### Scenario: The same run, the same phantoms
- **GIVEN** run seed 1 and the solo player
- **WHEN** the first 12 slots are asked for twice
- **THEN** both answers are the same, and another peer id or run seed gives another answer

#### Scenario: Nothing in the run changes
- **GIVEN** a solo player seeing things
- **WHEN** 120 s of phantoms are drawn
- **THEN** the body's position, health, energy, thirst and statuses and the session's children are as they were

#### Scenario: Solo, words where the false arrow would be
- **GIVEN** a solo player, offline, who sees things, and a bubble where the arrow would stand
- **WHEN** the false arrow's time comes
- **THEN** it is not drawn, as the real one would not be

#### Scenario: Solo, a false arrow with a list open
- **GIVEN** a solo player, offline, who sees things
- **WHEN** the crafting list is open, or they are at sea, as the false arrow's time comes
- **THEN** it is not drawn

#### Scenario: A false arrow the way of a friend
- **GIVEN** two players, the first seeing things, and the other down and out of the first one's view to the east
- **WHEN** the false arrow points east
- **THEN** it stands a step up or down the edge, over neither the friend's arrow nor their name, and the friend's arrow has not moved

### Requirement: Teammate pointers keep clear and hide
A teammate pointer and a downed teammate's name SHALL never cover a HUD window, the raft-site arrow, another pointer or another name: a pointer whose place is taken moves along its edge of the frame to the nearest clear place within the tuning's steps, downed teammates first, and is not drawn where there is none; a name with no clear place gives way to its first letter, and that to nothing. The name over the head of a friend who is in the picture is kept clear in the same way: no name of a pointer is written on it, and a pointer steps off it, or to where its own first letter does, to the nearest place there is for both, off the strip of health under that name too while there is one. With no such place the pointer stays where it was, and says the first letter or nothing. No pointer is drawn for a teammate who is in view, dead, on a crossing or not drawn in the world, and none at all while the local player is at sea or the crafting list, a sign note or a full screen is up. Solo, nothing is drawn in any of these cases.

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

#### Scenario: Two fall in one place
- **GIVEN** three players, two of them down side by side far to the north of the third
- **WHEN** the third one's HUD refreshes
- **THEN** two red arrows stand along the top, each with its own friend's name or first letter, and neither name nor arrow touches another

### Requirement: Whose arrow it is
While two or more living teammates are on the local player's island, the pointer of each one who is out of view and on their feet SHALL carry the start of their name (8 glyphs at most, data, and more only where that is the start of another friend's name too) beside it, in the colour of their square in the crew list lightened to read over the ground; where that would touch a HUD window it carries the first letter instead, and where that would too, nothing. Arrows so near each other that a name of one would touch another's arrow or name SHALL each carry the first letter, so one friend's name never reads as the name of all. Where two friends' first letters are the same, each carries as many as tell them apart, or their number where the names are the same (coop-networking "Names aboard are told apart"); capitals and accents tell nobody apart. Every arrow is placed before any name, whoever is down first, and an arrow whose first letter would lie on another arrow or on another arrow's letter steps on along its edge, as far as any arrow steps and no farther than that letter needs, so each has its own. A whole name, of whoever is down first, is written only where it lies on none of that. With one teammate the pointer carries no name while they stand, unless the site's arrow shows without its picture ("Which arrow is which"). With exactly 1 player, offline, nothing is drawn.

#### Scenario: Three friends the same way
- **GIVEN** four players on one island and three of them far to the east of the host's view
- **WHEN** the host's HUD refreshes
- **THEN** three arrows show on the east side, each with its own friend's name in that friend's colour, and no name or arrow touches another

#### Scenario: Three friends side by side
- **GIVEN** the same three far to the south, their arrows in a row at the foot of the view
- **WHEN** the host's HUD refreshes
- **THEN** each arrow has its own friend's first letter in that friend's colour

#### Scenario: Two players
- **GIVEN** a host and one client on the island, the client out of view and standing, and the raft's arrow with its picture
- **WHEN** the host's HUD refreshes
- **THEN** the arrow has no name

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** the raft site is out of view
- **THEN** only the raft's arrow shows, with no name

#### Scenario: Three names with one beginning
- **GIVEN** Yuni, Yoel and Yanet far to the south of the host's view, side by side
- **WHEN** the host's HUD refreshes
- **THEN** their arrows read "Yu", "Yo" and "Ya"

#### Scenario: Three friends to the east, read from the sofa
- **GIVEN** four players on one island, large letters on the host's screen, and three friends together far to the east
- **WHEN** the host's HUD refreshes
- **THEN** three arrows show on the east side, each with a name of its own

#### Scenario: Long names, down and standing, the way of the raft
- **GIVEN** four players, the raft and the three others far to the north of the host's view, two of these down with names of eleven letters
- **WHEN** the host's HUD refreshes, in either size of letters
- **THEN** each friend's arrow has at least their first letter, touches neither another arrow nor its letter, and is no more than three steps from where it points

### Requirement: Signs at the edge make room for the prompt
The signs that stand at the view's edge (the smoke inland, the rag on its pole, the arrows toward teammates) SHALL keep clear of the prompt, as they do of the HUD's windows and of what is being said: over a raft it stands as high as the signs along the top. The smoke and the rag SHALL also step along their edge off the name and the strip over a friend's head, where there is a place for them, and stay where they were where there is none. The same with exactly 1 player, offline.

#### Scenario: Solo, smoke to the north
- **GIVEN** one offline player beside the raft, whose prompt stands over the raft, and somebody's smoke at the top of the view above it
- **WHEN** both show
- **THEN** the smoke stands beside the prompt, and every word of the prompt is read

#### Scenario: A hurt friend stands where the smoke is
- **GIVEN** two players, somebody neither has met far to the east, and one of the two hurt and standing at the east edge of the other's picture
- **WHEN** the smoke shows at that edge
- **THEN** it stands above or below the friend's name, and every letter is read
