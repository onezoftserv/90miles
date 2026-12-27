## MODIFIED Requirements

### Requirement: The game's own pointer
The mouse's pointer SHALL be drawn in the master palette at the whole number the window draws the 640×360 view at, and drawn again when that number changes: an arrow, a glove that points over a button, a slider, an inventory slot or a crafting row that a click works on, and a bar over a text field. Over a button that is off it SHALL be the arrow. During a run it SHALL go once the mouse has rested 3 s over nothing that a click presses, and come back as the mouse moves or clicks; in the menus it stays, also in the one that stops a run alone. It changes nothing but what is seen. The same with exactly 1 player, offline.

#### Scenario: Alone on the title
- **GIVEN** exactly 1 player, offline, in a 1920×1080 window
- **WHEN** they move the mouse over "Jugar a solas"
- **THEN** the pointer is the glove, three screen pixels to each of its own

#### Scenario: Walking with the keys
- **GIVEN** exactly 1 player, offline, in a run, with the mouse left still over the sand
- **WHEN** three seconds pass
- **THEN** the pointer is gone, and it is back as soon as the mouse moves

#### Scenario: Solo, in the menu that stops the run
- **GIVEN** exactly 1 player, offline, who walks with the keys, with the pointer gone
- **WHEN** they press Esc and move the mouse
- **THEN** the pointer is back over the menu, and stays while the menu is open

### Requirement: Display scaling
The game SHALL draw its 640×360 view at the largest whole-number scale that fits the window, with black bars for the rest and nearest filtering unless the pixel filter is Suave. It opens in the largest window that fits the usable screen with its title bar (never under 2× for the bar's sake), or fullscreen if the player or the first launch chose it, unless a fixed scale (1× to 4×) is set. F11 or Alt+Enter toggles fullscreen at any time, also while the menu of a run alone has stopped the game. Solo and co-op behave the same.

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

#### Scenario: Solo, with the run stopped
- **GIVEN** exactly 1 player, offline, in a run with its menu open
- **WHEN** they press F11
- **THEN** the game goes fullscreen, once for the press, and the menu stays open
