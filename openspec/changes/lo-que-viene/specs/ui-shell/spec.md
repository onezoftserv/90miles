## ADDED Requirements

### Requirement: What is coming is drawn
The crossing's strip SHALL show the shore left behind, the shore ahead (a cay, or Florida's coast over the Strait) and, on the water between them at the share of the way gone, a picture of what the viewer rides: one for each vessel, and a swimmer for whoever has no vessel left. The clouds that announce a squall SHALL run along the whole top of the view, behind every window, from the warning until the squall starts. Every picture is in the master palette. The same with exactly 1 player, offline.

#### Scenario: Solo, halfway on a raft
- **GIVEN** one offline player halfway through a raft crossing
- **WHEN** they look at the strip
- **THEN** a raft stands in the middle of it, between a dim cay on the left and a green one on the right, with a lighter water behind it

#### Scenario: Solo, the raft breaks
- **GIVEN** one offline player whose raft has broken
- **WHEN** they look at the strip
- **THEN** a swimmer is where the raft was

#### Scenario: Solo, the last crossing
- **GIVEN** one offline player who has left the last island
- **WHEN** they look at the strip
- **THEN** the shore ahead is a coast with its lights on

## MODIFIED Requirements

### Requirement: Tide mark
While the local player is on an island, the HUD SHALL show a tide mark in the gap left of the clock window, touching neither it nor the meters window: a small window with a painted post on the shore and the water at its foot at low tide and up it at high tide; an arrow for the way the tide turns next (up at low tide, down at high tide); and three pips that go out as the turn comes, one left in the last third. On an island the last tide takes, the water SHALL stand higher on the post at each step, with no sand left at the last. Inside the tide's warning time the arrow and pips are orange. The mark reads this peer's tide and changes nothing; with no tide, and for a player at sea, it is hidden. It is the same for 1 player offline.

#### Scenario: The mark through a tide, solo
- **GIVEN** 1 player, offline, on the sandbar just after a turn to high
- **WHEN** the HUD refreshes, and again 2 s before the next flood at low tide
- **THEN** the mark first shows high water with three pips and no warning, then low water with one pip and the warning colour

#### Scenario: Clear of the windows
- **GIVEN** the mark shown
- **WHEN** its rectangle is compared with the clock window's and the meters window's edge at 136 px
- **THEN** it overlaps neither

#### Scenario: No tide, no mark
- **GIVEN** a session with no tide keeper
- **WHEN** the HUD refreshes
- **THEN** the mark is hidden

#### Scenario: Solo at sea
- **GIVEN** 1 player, offline, who has left the island on a raft
- **WHEN** the HUD refreshes
- **THEN** the mark is hidden
