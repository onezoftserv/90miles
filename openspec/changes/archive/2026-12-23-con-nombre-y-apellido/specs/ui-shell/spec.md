## ADDED Requirements

### Requirement: The look of a teammate's name over their head
While a teammate's name shows over their head ("HUD layout"), it SHALL have the game's dark line around every letter, and the health strip under it SHALL be a framed bar 18 px wide with 2 px of health in it: green, orange from the step where the Salud row warns (50 or less) and red from its alert step (25 or less). Any health at all SHALL show at least 1 px. Neither the night nor the weather SHALL dim them. The strip SHALL end on the head's anchor and cover no hair. No name SHALL cover another: with friends side by side, whoever stands nearest the viewer keeps their name in its place and the others' go up a row at a time, each strip still on its own head. A solo player sees no name over anybody.

#### Scenario: A hurt friend in the rain
- **GIVEN** two players on bright sand in a squall, one of them with 12 health
- **WHEN** the other looks at them
- **THEN** the name reads cream with a dark line round it, and the strip under it shows 2 px of red

#### Scenario: Three friends round a fire
- **GIVEN** four players, three of them hurt and a tile and a half apart
- **WHEN** the fourth looks at them
- **THEN** the three names stand one over another, every letter seen, and each strip stays over its own head

#### Scenario: One player offline
- **GIVEN** a run with exactly 1 player
- **WHEN** they are hurt
- **THEN** no name or strip shows over their head; their health is the Salud row

### Requirement: The look of the wait before a run
While a run that cannot start yet is being made, the screen SHALL show the voyage's raft on a few strokes of sea over the line that says so. The raft SHALL move a step up and down with the line's dots, and nothing else SHALL move.

#### Scenario: Going on with a kept run
- **GIVEN** one player who presses "Seguir el viaje" on a late island
- **WHEN** the island is still being made
- **THEN** the raft rides over the line until it is ready, and both go together

### Requirement: The look of what a dead player reads
While a dead player watches a teammate, the line that says whether they come back and the line of what their hands can do SHALL stand in one window centred over "Mirando a:", as wide as its words, with every key and button drawn as a key, clear of "Mirando a:". A solo player has no such window: their death ends the run.

#### Scenario: Dead beside a friend
- **GIVEN** two players offline from the net on one machine, one of them dead and watching the other
- **WHEN** they look for what they can still do
- **THEN** the window of the two lines stands over "Mirando a:" with none of their words covered, and E and F are drawn as keys

#### Scenario: One player offline
- **GIVEN** a run with exactly 1 player
- **WHEN** they play
- **THEN** no such window exists

### Requirement: The look of the wait of whoever was rowed away
While a co-op player waits for the coast guard to set them ashore, the line that counts the time left SHALL stand in a window as wide as it is, over the watching line and apart from it, with the notices over it, and marks of the world SHALL keep off it. Solo never gets here: a lone player rowed away has the run's end.

#### Scenario: Rowed away
- **GIVEN** a client whose player the coast guard rowed away, watching the host
- **WHEN** the wait is counted
- **THEN** "Te sueltan en 0:48: andan buscando gasolina." stands in its own window over "Mirando a:"

### Requirement: One name for each key
A key with a name instead of a letter SHALL have the same name in every line of the game: in Spanish Mayús, Ctrl, Alt, Intro, Espacio and Tab, in English Shift, Ctrl, Alt, Enter, Space and Tab.

#### Scenario: The bar in Spanish
- **GIVEN** one player with the game in Spanish and the keys as they come
- **WHEN** a line of the run names the key that strikes
- **THEN** it says "Espacio", as "Controles" does

### Requirement: The look of a dare
While a friend within reach dares the player to rock, paper, scissors, or the player has a hand to choose, the line of "The hands on screen" SHALL stand right over the item line, in the player's letter size, with every key and button drawn as a key, and a notice SHALL stand over it. Meanwhile the item line SHALL not say that the give key gives anything, and while a hand is to be chosen it SHALL not show at all. A solo player is never dared and has no such line.

#### Scenario: Three hands and a notice
- **GIVEN** two players, one of them choosing a hand with a coconut picked in the strip
- **WHEN** a notice says that the water ran out
- **THEN** the notice stands over the three hands, each beside its key, and nothing says that a key drinks or gives the coconut

#### Scenario: The friend walks off
- **GIVEN** two players, one dared by the other
- **WHEN** the one who dared walks out of reach
- **THEN** the line goes and the item line says again what the give key does; it comes back when they do

### Requirement: The look of a lost connection
The window that says the connection with the host was lost SHALL stand over the menus' own sea and sky, darkened, and not over a black screen, and its buttons SHALL have the menus' pictures. A question's window SHALL be as tall as what it says. A solo player loses no host.

#### Scenario: The host's computer goes off
- **GIVEN** a client in a run
- **WHEN** the host goes away
- **THEN** "Conexión perdida" stands over the sea, with "Volver a entrar" and "Volver" under it, each with its picture

### Requirement: The look of the letters written with a gamepad
In the window of letters a gamepad writes with, what is written SHALL stand in a field like the one it goes to, and the line that says what each button does SHALL draw the buttons as buttons, in Spanish and in English. The same with exactly 1 player, offline.

#### Scenario: A name with no keyboard
- **GIVEN** one player with a gamepad at their first launch
- **WHEN** they write their name
- **THEN** it grows in a field over the letters, and under them X, Y and Start are drawn beside what they do

## MODIFIED Requirements

### Requirement: Whose arrow it is
While two or more living teammates are on the local player's island, the pointer of each one who is out of view and on their feet SHALL carry the start of their name (8 glyphs at most, data) beside it, in the colour of their square in the crew list lightened to read over the ground; where that would touch a HUD window it carries the first letter instead, and where that would too, nothing. Arrows so near each other that a name of one would touch another's arrow or name SHALL each carry the first letter, so one friend's name never reads as the name of all. Every arrow is placed before any name. With one teammate the pointer carries no name while they stand. With exactly 1 player, offline, nothing is drawn.

#### Scenario: Three friends the same way
- **GIVEN** four players on one island and three of them far to the east of the host's view
- **WHEN** the host's HUD refreshes
- **THEN** three arrows show on the east side, each with its own friend's name in that friend's colour, and no name or arrow touches another

#### Scenario: Three friends side by side
- **GIVEN** the same three far to the south, their arrows in a row at the foot of the view
- **WHEN** the host's HUD refreshes
- **THEN** each arrow has its own friend's first letter in that friend's colour

#### Scenario: Two players
- **GIVEN** a host and one client on the island, the client out of view and standing
- **WHEN** the host's HUD refreshes
- **THEN** the arrow has no name

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** the raft site is out of view
- **THEN** only the raft's arrow shows, with no name
