## MODIFIED Requirements

### Requirement: HUD windows never stack
The rest hint that stands for as long as the place allows a rest SHALL hide while a HUD window of its session lies on its strip (the libreta's card, the note label) and show again when that window leaves. A line the rest overlay tells for a while (what broke a sleep, the night's tip) SHALL sit under that window instead and return to the strip when it leaves. A page of the libreta SHALL not show while the crafting list, the item's card or the quick-chat wheel is open over the page's place; it waits with the reading time it has left. A note under the clock SHALL wait the same way while a sign is being read, and a page at the foot of the view SHALL stand over a notice of two rows. The same holds with exactly 1 player.

#### Scenario: The run's first card
- **WHEN** one player offline stands where a rest is possible while the libreta's first card shows
- **THEN** "Echar una siesta" does not show, and shows on its strip once the card has left

#### Scenario: Solo, woken under a page
- **GIVEN** one player offline and a page of the libreta on show
- **WHEN** a line of the rest overlay with its own time is told
- **THEN** it shows whole under the page

#### Scenario: Solo, a page comes while the crafting list is open
- **GIVEN** one player offline with the crafting list open
- **WHEN** the libreta writes a page
- **THEN** no page shows over the list, and it shows for its whole reading time once the list is closed

### Requirement: Objective row
The objective row SHALL name the local player's current goal in the session's language ("Objective while building the raft", "Objective at launch and at sea"), in a line that fits, inside (206,32) to (434,42), beside a small flag, and be hidden when no goal applies, while a sign note is open or a paper card shows in its place, while a screen is over the run and while the run summary shows. It reads only synced state, so a client's row follows the host's. Drawing only. With exactly 1 player, offline, the run can be won by following the row alone.

#### Scenario: A solo player's first frame
- **GIVEN** a solo run, offline, with exactly 1 player, once the run's opening card has left
- **WHEN** the HUD is drawn
- **THEN** the row reads "Arma la balsa: 0/6 madera" behind a small yellow flag, in a thin dark window inside (206,32) to (434,42), centred under the clock row

#### Scenario: The opening card leaves the rows in view
- **GIVEN** a solo run, offline, with exactly 1 player, whose opening card shows
- **WHEN** the HUD is drawn
- **THEN** the card's top is at y 44, centred on the view, under the objective row, and the objective row and the journey row both show

#### Scenario: A card at sea covers the row
- **GIVEN** a solo player, offline, with exactly 1 player, riding a crossing while a libreta card shows
- **WHEN** the HUD is drawn
- **THEN** the card's top is at y 22, centred on the view, the objective row and the journey row are hidden, and both show the moment the card leaves

#### Scenario: The sign note covers the row
- **GIVEN** a solo player, offline, with the objective row shown
- **WHEN** they open the hut note, and then close it
- **THEN** the objective row is hidden while the note is open and shows again after

#### Scenario: English
- **GIVEN** a solo player, offline, in English, with an empty inventory on the sandbar
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Build the raft: 0/6 wood"

## ADDED Requirements

### Requirement: Windows as wide as their words
A window that says one thing and leaves (a notice, the crossing's line, a note under the clock, a sign, a page of the libreta, the rest overlay's line, a call window, a speech bubble, a prompt) SHALL be as wide as its words and their margins, up to the most its own requirement allows, and stay centred where it stands. Words that take more than one row SHALL break into rows about as long as each other: the narrowest width that takes no more rows than the widest allowed. The same holds in both languages, with large letters, and with exactly 1 player.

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
