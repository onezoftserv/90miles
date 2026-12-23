## MODIFIED Requirements

### Requirement: Display scaling
The game SHALL draw its 640×360 view at the largest whole-number scale that fits the window, with black bars for the rest and nearest filtering unless the pixel filter is Suave. It opens in the largest window that fits the usable screen with its title bar (never under 2× for the bar's sake), or fullscreen if the player or the first launch chose it, unless a fixed scale (1× to 4×) is set. F11 or Alt+Enter toggles fullscreen at any time. Solo and co-op behave the same.

#### Scenario: Launch on a 1080p desktop
- **GIVEN** a 1920×1080 screen whose usable area is 1920×1040
- **WHEN** the game launches windowed with the automatic scale
- **THEN** the window is 1280×720 and the view is drawn at 2×

#### Scenario: A taskbar that hides itself
- **GIVEN** 1 player with a 1920×1080 screen whose usable area is all of it
- **WHEN** the game launches windowed with the automatic scale
- **THEN** the window is 1280×720 and its title bar can be seen

#### Scenario: Fullscreen on a 1080p screen
- **WHEN** the player presses F11
- **THEN** the game goes fullscreen and the view is drawn at 3×, and pressing F11 again returns to the window

#### Scenario: Fixed scale
- **GIVEN** the scale setting is 1×
- **WHEN** the game launches windowed
- **THEN** the window is 640×360

## ADDED Requirements

### Requirement: First launch on a small screen
The first time it is opened, the game SHALL take the whole screen when the taskbar and a title bar leave no room for a window at 2× and the whole screen does, and SHALL open in a window otherwise. The choice is kept as the fullscreen setting, and the player's own later choice stands. A window SHALL be placed so that its title bar is in sight whenever the picture and the bar both fit. Solo and co-op behave the same.

#### Scenario: A 1366×768 laptop
- **GIVEN** 1 player, offline, who opens the game for the first time on a 1366×768 screen with a taskbar
- **WHEN** the first window shows
- **THEN** the game is on the whole screen at 2×, and F11 leaves it and is remembered

#### Scenario: A 1280×800 laptop
- **GIVEN** a first launch on a 1280×800 screen with a taskbar of 48 px
- **WHEN** the first window shows
- **THEN** it is a window of 1280×720 whose title bar and X can be seen

#### Scenario: A copy that was opened before
- **GIVEN** a player on a small screen whose settings say "window"
- **WHEN** the game opens, also when the player id kept beside it is missing or damaged
- **THEN** it opens in a window
