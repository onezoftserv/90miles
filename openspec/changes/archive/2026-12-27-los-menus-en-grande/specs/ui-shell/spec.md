## MODIFIED Requirements

### Requirement: Large text
With "Grande" the words read in a run SHALL be drawn with 16 px letters: talk and scene cards, signs and found texts, the libreta's card, notes, notices, prompts and speech bubbles in rows 16 px apart, and the item card, the crafting list and the trade, choice, dominoes, locker and set-piece panels in rows 15 px apart, with the item line over the slots as tall as its letters. Each window grows to hold its text, stays clear of the meters, the clock, the notice row and the slots, and no word is lost. The item card and the crafting list read over the libreta's card. The halves of the domino padlock are twice as large. The sky panel's picture keeps its size; the run's own windows are in "Large letters reach the run's windows" and the menus in "Menus in large letters on a computer". Solo: the same.

#### Scenario: A long line of talk
- **GIVEN** "Grande" and 1 player talking to Ramón
- **WHEN** he says his longest line
- **THEN** all of it shows inside the card

#### Scenario: Any item's card
- **GIVEN** "Grande" and 1 player holding any item of the game, in Spanish or in English
- **WHEN** they open its card
- **THEN** all its words show, inside the view and clear of the meters, the clock, the notice row and the slots

#### Scenario: A trade in large letters
- **GIVEN** "Grande" and 1 player at Ramón's trade panel
- **WHEN** it opens
- **THEN** his offers, his mood and the keys read in large letters in the same rows

#### Scenario: Back to normal
- **WHEN** the player picks "Normal" again
- **THEN** every window reads as before

### Requirement: First-launch name
While the player name is "Balsero" and this install has never been asked, the title SHALL open a name window over the menu: "¿Cómo te llamas?", a text field with the focus, "Listo" and, on a computer, "Letra grande", which is written in letters of 16 px with either size. "Listo" or Enter saves the cleaned name, and a blank keeps "Balsero". Esc skips. Either way the install is marked as asked and never asked again; "Ajustes" still changes the name. A join from outside the game goes ahead, and the window waits for a later title.

#### Scenario: A first launch, solo
- **GIVEN** a fresh install, offline, with exactly 1 player
- **WHEN** the title shows
- **THEN** the name window is open with the text field focused, and no title button has the focus

#### Scenario: Large letters before anything else
- **GIVEN** the name window on a first launch on a computer, offline, with exactly 1 player, and "Yuni" written in it
- **WHEN** the player goes down to "Letra grande" with the arrows or the stick and presses it
- **THEN** "Grande" is saved, the window and the title are in the large letters, "Yuni" is still written, and the same button, now "Letra normal", has the focus and takes it all back

#### Scenario: A name given
- **GIVEN** the name window on a first launch
- **WHEN** the player types "Dayana" and presses Enter
- **THEN** the name is "Dayana" and saved, the window closes, "Jugar a solas" has the focus, and the next launch opens no window

#### Scenario: Skipped
- **GIVEN** the name window on a first launch
- **WHEN** the player presses Esc
- **THEN** the name stays "Balsero", the window closes, and the next launch opens no window

#### Scenario: A name already chosen
- **GIVEN** an install whose saved name is "Yuni" from before this change
- **WHEN** the title shows
- **THEN** no name window opens

### Requirement: The libreta is a notebook
The libreta page SHALL be drawn as a notebook open on its wire: the writing on the left page, the route on the right one, both as wide. A section's heading is underlined, and every heading stands in another ink than what it heads. With "Grande" the writing and the route's words SHALL be large and keep to their page. The route SHALL run between two shores over a sea that darkens with each act, with an island for each stop, dots for the way ahead and a line for the way sailed, and the party's raft where the party is, ashore or between two stops.

#### Scenario: On island 3, exactly 1 player, offline
- **GIVEN** a solo player on island 3
- **WHEN** the libreta opens
- **THEN** the writing ends before the wire and the route begins after it, the raft stands at "Milla 20", the stops behind are joined by a line and the ones ahead by dots

#### Scenario: Large text
- **GIVEN** a solo player with "Grande"
- **WHEN** the libreta opens
- **THEN** every line of the writing is in large letters inside the left page, and the route's stops are in large letters too, apart from each other

## ADDED Requirements

### Requirement: Menus in large letters on a computer
On a computer, while "Tamaño de la letra" is "Grande", every window of the shell SHALL be read in letters of 16 px, with whatever is pressed at least 24 pixels of the picture high, none over another and nothing cut or off the picture, whatever they say, in Spanish and in English, from the title and in a run: the first window, the title and its questions, the oficios, "Tu pinta", "Recuerdos" with all its sides, "Unirse", the invitation, "Toc, toc", the lobby, the summary, the ending's libreta, "Ajustes", "Sonido", "Comodidad", "Contar un fallo", "Controles", the keys, the credits, the lost connection, the run's menu, the libreta and the map. Each SHALL keep every button and setting that a computer has in it; the lobby's note gives its place to the line of who knocked, the libreta leaves out the route's heading and the line under it that names the stretch, or says that they are at sea, and the map names only the kinds that are on the chart.

The fonts, the places and the order of the focus that other requirements give for a window are those of "Normal". With "Grande" the title has what is played alone in a column at the left and with others in one at the right, the other four buttons in one row at the foot, and what the focused button does standing still between the columns.

With "Normal" every window SHALL be the one its scene draws, also after coming back from "Grande". Nothing is sent and the run is the same. Solo: the same, offline.

#### Scenario: Normal
- **GIVEN** "Normal" on a computer
- **WHEN** any of those windows opens
- **THEN** each piece of it has the place, the size and the letters of its scene

### Requirement: Large menus with keys or a gamepad
On a computer, while "Tamaño de la letra" is "Grande", every button of a window SHALL be reached with the arrows and with a gamepad. A text, or the summary's list, with more than it shows SHALL be read to its end with up and down, one step for each push of a stick and going on by itself while it is held, and only then does the press go on to the next button. In a list of buttons each push is one row, and the row with the focus is always in sight. In the libreta up and down are always the writing's, and left and right walk the notes and "Volver" ("Libreta page"). The map SHALL show the whole island, and a name beside it SHALL ring its marks when it is pressed. Solo: the same.

#### Scenario: A summary longer than its window
- **GIVEN** "Grande" and a run of 1 player that filled the summary
- **WHEN** they press down
- **THEN** the list goes on to its last line, with "Otra vez" in sight all the time

#### Scenario: The map with a gamepad
- **GIVEN** "Grande" and exactly 1 player, offline, on an island with the charts
- **WHEN** they open the map and press the name of a mark
- **THEN** the whole island is in sight and every mark of that kind is ringed

### Requirement: The size of the letters is seen as it is picked
On a computer, a change of "Tamaño de la letra" SHALL be seen at once in the window it is made in and in the ones under it, from the title and inside a run, with the focus still on the choice. On a phone the menus are always in the large letters ("Menus for a finger"), and the choice is for the words of the run. Solo: the same.

#### Scenario: Alone, picked in the middle of a run
- **GIVEN** exactly 1 player, offline, in a run with "Normal"
- **WHEN** they open the run's menu, "Ajustes" and "Comodidad" and pick "Grande"
- **THEN** "Comodidad" is in large letters at once with the focus on "Tamaño de la letra", and so is the run's menu under it, and "Normal" takes both back
