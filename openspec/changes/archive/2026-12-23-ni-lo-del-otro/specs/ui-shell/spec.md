## ADDED Requirements

### Requirement: Marks at the view's edge keep clear of what is said
The arrow to the raft, the arrows to the other players and the smoke inland SHALL not be drawn over any speech bubble on show, whoever is speaking: the player, a friend or somebody on the island. An arrow to another player and the smoke SHALL slide along the view's edge until they are clear, and wait where there is no room; the arrow to the raft keeps its place and SHALL be hidden until the line is gone. The same holds for exactly 1 player, offline.

#### Scenario: Somebody else speaks beside a lone player
- **GIVEN** exactly 1 player, offline, who says nothing, and somebody beside them who speaks
- **WHEN** the arrow to the raft or the smoke inland would be drawn over that line
- **THEN** the arrow to the raft is hidden until the line goes, and the smoke stands clear of it or waits

## MODIFIED Requirements

### Requirement: When the raft-site arrow hides
The raft-site arrow SHALL be hidden while what it points at (the site, or the roof while the goal is one) is on screen, while the local player has left the island on a crossing, while the crafting list or a sign note is open, while a screen is over the run, while it would touch a window of the HUD, a speech bubble, whoever is speaking, or a call of the guard, and while the player waits for the hurricane to pass under cover or has only a pit to dig. With exactly 1 player, offline, the same holds.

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
