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
