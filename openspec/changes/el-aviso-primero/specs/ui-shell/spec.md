## MODIFIED Requirements

### Requirement: Nothing covers the cutter's warning
From a cutter's call to the end of its sweep or chase, and while any other danger's call has the crossing's line row (crossing "A danger's call comes first"), on the crossing the viewer rides, the libreta's card SHALL not show: a page on show steps aside with the reading time it has left and comes back after, and a new page waits. No spoken need starts a speech bubble in that time; it waits as under a full screen. Each peer does this for its own screen. The same holds with exactly 1 player.

#### Scenario: Solo, a page open as the cutter calls
- **GIVEN** a solo player at sea reading a libreta page with 4 s left
- **WHEN** the cutter is called, and later loses the raft in the dark
- **THEN** the page is hidden from the call on and shows again afterwards for its 4 s

#### Scenario: Solo, thirsty as the cutter calls
- **GIVEN** a solo player at sea whose thirst falls below 25 after the call
- **WHEN** the cutter passes
- **THEN** the thirst line is said after the pass, not over the warning

#### Scenario: Solo, a page open as a squall nears
- **GIVEN** a solo player at sea, not tied down, reading a libreta page
- **WHEN** the squall is 10 s away
- **THEN** the page is hidden until they tie down or it has hit, and then shows for the time it had left
