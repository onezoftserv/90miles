## ADDED Requirements

### Requirement: The game opens as its window was
From its second start on, the program SHALL open on the whole screen or in a window as the game last sized it, at the same size and place, before the title is ready, and the picture it waits with SHALL have the title's own size there, enlarged by whole pixels, so that nothing moves when the title comes. On the first start, after a window on another screen, or when what was kept cannot be read, it SHALL open as a new game does and the settings size it as the title comes. The player's settings SHALL still decide. Nothing of this on a phone. The same with exactly 1 player, offline.

#### Scenario: Alone on a small laptop
- **GIVEN** exactly 1 player, offline, on a 1366×768 screen, whose game opened on the whole screen once
- **WHEN** they open it again
- **THEN** the sundown stands on the whole screen from the first moment, twice its size with black around it, and the title's buttons come up over it

#### Scenario: A window
- **GIVEN** a game last seen in a 1920×1080 window on a 2560×1440 screen
- **WHEN** it opens again
- **THEN** the window that waits has that size and place

#### Scenario: Another screen since then
- **GIVEN** a game last seen in a window on a laptop's own screen
- **WHEN** a second screen stands to its left and the game opens again
- **THEN** the title comes up on the laptop's own screen

#### Scenario: What was kept is broken
- **GIVEN** a file that cannot be read
- **WHEN** the game opens
- **THEN** it opens as the first time and leaves a good one
