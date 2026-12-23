## MODIFIED Requirements

### Requirement: Shared theme
Every screen SHALL use one theme. The big font (Noventa Grande), at 32 px for the logo and 16 px for headings and window tabs only, has a word space of at least 5 px at 16 px. The small font (Noventa Chica) at 8 px is used for every other text: body lines, buttons, check boxes, dropdowns and their lists, text fields and error lines. Both are drawn without smoothing. One window kit is drawn only in master palette colours, each piece with a 1 px dark outline and corners rounded by a stepped pixel: dark windows 94% opaque over the world and whole where they lie over another window (a run's menus), cream paper windows for notes, paper panels in menus, and sea-blue buttons with a sun-yellow focus ring. Player-facing text is Spanish first. Keyboard and gamepad move the focus on every screen.

#### Scenario: A new screen
- **WHEN** a screen is added without styling of its own
- **THEN** it shows the game's fonts, panels and buttons

#### Scenario: Crisp text
- **WHEN** any text is drawn
- **THEN** its pixels are whole (no smoothing between font pixels)

#### Scenario: Windows in the game palette
- **WHEN** the window kit's images are checked
- **THEN** every pixel is a master palette colour, fully opaque or fully transparent, and every window piece's outer corner pixel is transparent

#### Scenario: HUD windows over the world
- **GIVEN** a solo run, offline, with exactly 1 player standing on sand
- **WHEN** the HUD is drawn
- **THEN** the meters, the day phase and the strip each sit on a dark window drawn at 94% opacity, with no window square-cornered and no window in a colour outside the master palette

#### Scenario: Word gaps in menus
- **GIVEN** a solo player whose run has ended in a death
- **WHEN** the run summary shows its heading "Fin del viaje"
- **THEN** each space between two words of the heading is at least 5 px wide at 16 px

#### Scenario: Focus keeps the corner
- **GIVEN** the title screen with "Jugar solo" focused
- **WHEN** the button is drawn
- **THEN** its sun-yellow focus ring follows the button's stepped corner and no backdrop pixel shows between the ring and the button

#### Scenario: Digits in a text field
- **GIVEN** a solo player, offline, on the join screen
- **WHEN** they type "192.168.1.70"
- **THEN** the field draws it in the small font at 8 px, every digit as wide, and the buttons below it are in the small font too

#### Scenario: A run's menu over the pause
- **GIVEN** exactly 1 player, offline, with the run paused
- **WHEN** they open the settings
- **THEN** nothing of the window behind shows through the settings' window

### Requirement: A window over the settings dims them
"Comodidad", "Sonido" and every other window opened over a menu SHALL stand alone: the window it covers goes while it is open, the page behind is dark, and all of it is back, with the focus where it was, when it closes. The window that asks for the oficio SHALL take the title's logo, menu and signs away in the same way; the title's questions and the window that asks the name SHALL take its menu and signs, and leave the logo.

#### Scenario: Solo, the sound window
- **GIVEN** one player on the settings, on the title or in a run
- **WHEN** they open "Sonido"
- **THEN** no button and no word of the settings shows round it, and the settings are back when it closes

#### Scenario: Solo, the oficio over the title
- **GIVEN** exactly 1 player, offline, on the title
- **WHEN** they pick "Jugar solo"
- **THEN** the oficio window stands over the sea alone, and the title is whole again if they go back

## ADDED Requirements

### Requirement: Words of the HUD are drawn whole
Every sign, row and window of the HUD SHALL draw its words with their accents and the caps of its keys with all their rows, in both languages and both sizes of letter. A word too long for its row SHALL be cut at its side and nowhere else.

#### Scenario: Solo, the hour of the day
- **GIVEN** exactly 1 player, offline, at noon
- **WHEN** the HUD says "Mediodía"
- **THEN** the accent is drawn whole

#### Scenario: Solo, a key on the prompt
- **WHEN** the prompt says "[E] Recoger"
- **THEN** the cap of the E has its first and its last row, and the ring of a timed hold stands level with it

### Requirement: No row holds one short word
A text of a menu, of a card or of a person that takes more than one row SHALL NOT end in a row shorter than a quarter of the others because one short word was left over: its rows break earlier. It SHALL take no more rows for it than it took. A count SHALL stay on the row of the thing it counts.

#### Scenario: Solo, the title's hint
- **GIVEN** exactly 1 player, offline, on the title
- **WHEN** the first button's hint takes several rows
- **THEN** its last row is no single short word, in either language

#### Scenario: Rows as they were
- **WHEN** a text's last row is long enough by itself
- **THEN** the text is broken where it was

### Requirement: The downloaded game breaks its rows as the tested one
The exported game SHALL carry the engine's own rules for where a row may break, so that every text takes the rows it takes in the project, and a space that never breaks holds.

#### Scenario: A count in the exported game
- **GIVEN** exactly 1 player, offline, in the exported game
- **WHEN** a recipe's row in the libreta is full after "0/3"
- **THEN** the count goes down with its thing, as in the project

### Requirement: A list shows whole rows and the whole ring
A scrolled list of a menu SHALL keep what it cuts inside its window's frame, and SHALL show the yellow ring of the row in focus on all four sides, at both ends of the list too.

#### Scenario: Solo, down a long list
- **GIVEN** exactly 1 player, offline, on the page of the keys
- **WHEN** they walk down past the last row on show
- **THEN** the row in focus has its ring whole

### Requirement: What is closed looks closed
In the dark look of a run's menu an empty check box SHALL be an empty box. A choice that is closed or waits SHALL look so before it is pressed, with words that can still be read.

#### Scenario: Solo, a box in a run
- **GIVEN** exactly 1 player, offline, in the settings of a run
- **WHEN** a check box is off
- **THEN** it is drawn as a dark box with a pale edge, and with its mark when it is on

#### Scenario: Solo, a closed oficio
- **GIVEN** a fresh profile on the oficio window
- **WHEN** the last row is closed
- **THEN** its plate and its icon are pale and "(cerrado)" can be read

### Requirement: One sign gives way whole
Where two signs of the HUD meet, one of them SHALL go whole or stand clear, and none is cut in two. Under a paper (a sign's note, a page of the libreta, the night sky) the tide mark, the compass and the journey's row go while they would be cut. Under a window open over the left side (the crafting list, a trade, a set piece, a raft's locker) the raft's chip and a companion's badge go in the same way, and the places of the others stay. A friend's name and strip go under the prompt and under the plate of what somebody points at. The plate takes a side clear of windows, bubbles and the prompt, and of the friends' names and this player's own figure where there is such a side. A bubble keeps clear of the dominoes' window.

#### Scenario: Solo, the night sky
- **GIVEN** exactly 1 player, offline, ashore with the broken compass
- **WHEN** they look at the sky with the charts
- **THEN** the journey's row, the tide mark and the compass show no half over the window, and are back when it closes

#### Scenario: A name under the prompt
- **GIVEN** two players, one of them hurt, side by side at a sign
- **WHEN** the prompt of the sign covers the name of the hurt one
- **THEN** the name and its strip are not drawn, and come back as the prompt goes

#### Scenario: Alone
- **GIVEN** exactly 1 player
- **THEN** there are no names, plates or strips of friends to give way
