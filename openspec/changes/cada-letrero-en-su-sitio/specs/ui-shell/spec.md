## MODIFIED Requirements

### Requirement: When the raft-site arrow hides
The raft-site arrow SHALL be hidden while the site is on screen, while the local player has left the island on a crossing, while the crafting list or a sign note is open while a screen is over the run, and while it would touch a window of the HUD or what the local player is saying. With exactly 1 player, offline, the same holds.

#### Scenario: No arrow at sea
- **GIVEN** a solo player, offline, on a crossing
- **WHEN** the HUD is drawn
- **THEN** no raft-site arrow shows

#### Scenario: Solo speaks where the arrow is
- **GIVEN** a solo player, offline, with the raft site off the top of the screen
- **WHEN** they say a line whose window reaches the arrow
- **THEN** the arrow is hidden until the line goes

### Requirement: Windows as wide as their words
A window that says one thing and leaves (a notice, the crossing's line, a note under the clock, a sign, a page of the libreta, the rest overlay's line, a call window, a speech bubble, a prompt) SHALL be as wide as its words and their margins, up to the most its own requirement allows, and stay centred where it stands. Words that take more than one row SHALL break into rows about as long as each other: the narrowest width that takes no more rows than the widest allowed, counted as the letters are laid out: no row opens with a full stop, a comma or a closing mark, so the word that does goes with the one before it. The same holds in both languages, with large letters, and with exactly 1 player.

#### Scenario: Solo, a short notice
- **GIVEN** one player offline
- **WHEN** the notice row shows "Eso no se come."
- **THEN** its window is as wide as those words and their margins, centred on the view, not 400 px

#### Scenario: Solo, a long notice
- **GIVEN** one player offline
- **WHEN** a line that takes two rows shows on the notice row
- **THEN** the shorter row is at least half as long as the longer one, and no word is lost

#### Scenario: Solo, a short sign
- **GIVEN** one player offline at the crossed sticks
- **WHEN** they read them
- **THEN** the note is narrower than 240 px, centred, with every word whole

#### Scenario: Solo, a line that goes on after a pause
- **GIVEN** one player offline whose head the gull has just hit
- **WHEN** they say "¡Me cagó el galleguito! ...Bueno, dicen que es buena suerte."
- **THEN** the bubble has as many rows as were counted for it, and none of one short word
