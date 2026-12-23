## MODIFIED Requirements

### Requirement: Raft-site arrow
While the current island's raft site or built raft has its centre outside the view, the local player's HUD SHALL draw one small arrow pointing at it, where the line from the view's centre to the site crosses the frame (8,96) to (632,300), which keeps it off the HUD's windows, the horizon band and the bottom band. It points at the level's site by its name, never at another build site or anything secret. While the objective row sends the player under a roof against the hurricane, the arrow points at that roof instead, by the same rules. Solo, it points from the player's own view.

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

### Requirement: When the raft-site arrow hides
The raft-site arrow SHALL be hidden while what it points at (the site, or the roof while the goal is one) is on screen, while the local player has left the island on a crossing, while the crafting list or a sign note is open, while a screen is over the run, while it would touch a window of the HUD or what anybody on screen is saying, and while the player waits for the hurricane to pass under cover or has only a pit to dig. With exactly 1 player, offline, the same holds.

#### Scenario: No arrow at sea
- **GIVEN** a solo player, offline, on a crossing
- **WHEN** the HUD is drawn
- **THEN** no raft-site arrow shows

#### Scenario: Solo speaks where the arrow is
- **GIVEN** a solo player, offline, with the raft site off the top of the screen
- **WHEN** they say a line whose window reaches the arrow
- **THEN** the arrow is hidden until the line goes

#### Scenario: A friend speaks where the arrow is
- **GIVEN** two players side by side with the raft site off the top of the screen
- **WHEN** the other one says a line whose window reaches the arrow
- **THEN** the arrow is hidden until the line goes

### Requirement: A teammate who is seeing things
Each client SHALL draw a small mark (three dots drifting over the head) over every other living player whose synced `hallucinating` flag is on, and never that player's phantoms. The mark is not drawn where it would cross what somebody is saying. No mark is drawn over the local player, whose own cue is the Ánimo row and the veil; so in a solo run there is no mark and nothing is lost.

#### Scenario: Host and client
- **GIVEN** a host and a client, and the host forces visions on the client's player
- **WHEN** the flag reaches the client
- **THEN** the client's view shows that player's phantoms and no mark; the host's view shows the mark over that player and no phantom

#### Scenario: Solo
- **GIVEN** one offline player seeing things
- **WHEN** the view is drawn
- **THEN** no mark is drawn
