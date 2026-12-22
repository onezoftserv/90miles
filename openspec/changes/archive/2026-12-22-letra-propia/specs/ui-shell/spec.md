## MODIFIED Requirements

### Requirement: Shared theme
Every screen SHALL use one theme. The big font (Noventa Grande), at 32 px for the logo and 16 px for headings and window tabs only, has a word space of at least 5 px at 16 px. The small font (Noventa Chica) at 8 px is used for every other text: body lines, buttons, check boxes, dropdowns and their lists, text fields and error lines. Both are drawn without smoothing. One window kit is drawn only in master palette colours, each piece with a 1 px dark outline and corners rounded by a stepped pixel: dark windows 94% opaque over the world, cream paper windows for notes, paper panels in menus, and sea-blue buttons with a sun-yellow focus ring. Player-facing text is Spanish first. Keyboard and gamepad move the focus on every screen.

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

### Requirement: Readable HUD and menu text
HUD and menu text SHALL have a contrast of at least 4.5:1 against the fill it is drawn on, except the alert red, which may go down to 4:1 on the dark window for a short alert word (Sangrando, Caído, Muerto), a critical meter's label or a pulsing value. HUD text is the small font at 8 px. In menus the logo is the big font at 32 px and headings and window tabs at 16 px; buttons, fields and body text are the small font at 8 px. Meter labels sit on the window, never on a bar.

#### Scenario: Meter labels on the window
- **GIVEN** a solo run, offline, with exactly 1 player and every meter at 50
- **WHEN** the meters window is drawn
- **THEN** each label is cream on the dark window at 13:1 or more, and no label pixel lies on a bar

#### Scenario: Menu text
- **WHEN** the title, settings, lobby, join, credits and run summary screens are drawn
- **THEN** every label drawn on a panel or a button that is not disabled reaches at least 4.5:1 against it, a heading in the big font at 16 or 32 px and everything else in the small font at 8 px

#### Scenario: Alert words
- **GIVEN** a co-op HUD showing a downed teammate and its own player bleeding
- **WHEN** "Caído" and "Sangrando" are drawn
- **THEN** each is in the alert red at 4:1 or more on the dark window

### Requirement: Objective row
The objective row SHALL name the local player's current goal in the session's language ("Objective while building the raft", "Objective at launch and at sea"), in a line that fits, inside (152,32) to (380,42), and be hidden when no goal applies, while a sign note is open or a paper card shows in its place, while a screen is over the run and while the run summary shows. It reads only synced state, so a client's row follows the host's. Drawing only. With exactly 1 player, offline, the run can be won by following the row alone.

#### Scenario: A solo player's first frame
- **GIVEN** a solo run, offline, with exactly 1 player, once the run's opening card has left
- **WHEN** the HUD is drawn
- **THEN** the row reads "Arma la balsa: 0/6 madera" in a thin dark window inside (152,32) to (380,42), centred under the clock row

#### Scenario: The opening card leaves the rows in view
- **GIVEN** a solo run, offline, with exactly 1 player, whose opening card shows
- **WHEN** the HUD is drawn
- **THEN** the card's top-left corner is at (200,44), under the objective row, and the objective row and the journey row both show

#### Scenario: A card at sea covers the row
- **GIVEN** a solo player, offline, with exactly 1 player, riding a crossing while a libreta card shows
- **WHEN** the HUD is drawn
- **THEN** the card is at (200,22), the objective row and the journey row are hidden, and both show the moment the card leaves

#### Scenario: The sign note covers the row
- **GIVEN** a solo player, offline, with the objective row shown
- **WHEN** they open the hut note, and then close it
- **THEN** the objective row is hidden while the note is open and shows again after

#### Scenario: English
- **GIVEN** a solo player, offline, in English, with an empty inventory on the sandbar
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Build the raft: 0/6 wood"

## ADDED Requirements

### Requirement: Letters of the game's own
Every text SHALL be drawn in the game's own two pixel fonts, each letter as wide as it needs and every digit as wide as the others, built from drawings kept as text (`tools/art/letters/`). They SHALL hold every letter of every shipped text in Spanish and English. A window SHALL work out what fits by measuring its words, never by counting letters, at the size they are read at.

#### Scenario: A solo player reads a long item line
- **GIVEN** exactly 1 player, offline, with "Vaso de agua de lluvia" selected beside a downed teammate named with 16 letters
- **WHEN** the item line shows
- **THEN** it names the item, the key, the verb and the whole teammate, and nothing is cut

#### Scenario: No letter from elsewhere
- **WHEN** every text of the content, the scenes and the English translation is read
- **THEN** both fonts draw each of its letters themselves

#### Scenario: A counter that runs
- **WHEN** a number on the HUD goes from 11 to 88
- **THEN** its place and its width stay the same

### Requirement: Keys drawn as keys
A key or button named between brackets in any text SHALL be drawn as one key cap with the name on it, in the text's colour, for every input the game names on a keyboard, an Xbox, a PlayStation and a Nintendo gamepad. A name with no cap SHALL show between its brackets. A row SHALL never break inside one.

#### Scenario: Solo, a prompt
- **GIVEN** exactly 1 player, offline, beside a palm
- **WHEN** the prompt shows
- **THEN** its "[E]" is a key with an E on it

#### Scenario: A gamepad's cross
- **GIVEN** exactly 1 player, offline, using a gamepad, and a line with "[Cruz ↑]" at the end of a row
- **WHEN** the row is broken
- **THEN** the key is whole on one row
