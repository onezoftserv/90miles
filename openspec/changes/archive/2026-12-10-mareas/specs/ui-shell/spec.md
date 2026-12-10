# Spec Delta

## ADDED Requirements

### Requirement: Tide mark
While the local player is on an island, the HUD SHALL show a tide mark in the gap left of the clock window, touching neither it nor the meters window: a column of water, low over sand at low tide and high at high tide; an arrow for the way the tide turns next (up at low tide, down at high tide); and three pips that go out as the turn comes, one left in the last third. Inside the tide's warning time the arrow and pips are orange. The mark reads this peer's tide and changes nothing; with no tide (a crossing) it is hidden. It is the same for 1 player offline.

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
