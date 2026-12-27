## MODIFIED Requirements

### Requirement: Menus for a finger
On a phone a menu SHALL be read in the large letters, and whatever is pressed in it SHALL be at least 32 pixels of the picture high and wide, with none over another. Nothing in a menu SHALL be cut or off the picture, in Spanish or in English. On a computer with "Normal" the same windows SHALL stay as their scenes draw them; with "Grande" they have a layout of their own ("Menus in large letters on a computer", ui-shell).

#### Scenario: Alone, from the name to the run
- **GIVEN** exactly 1 player on a phone, with no network
- **WHEN** they write their name, press "Jugar a solas", tap an oficio and tap it again
- **THEN** the run starts, and each tap was on something at least 32 pixels high

#### Scenario: A computer
- **GIVEN** "Normal" in "Tamaño de la letra"
- **WHEN** the oficio window opens on Windows
- **THEN** its place, its size, its letters and its buttons are the ones they were

### Requirement: Settings, joining and credits for a finger
On a phone Ajustes, Sonido, Comodidad, Unirse, the credits and the lost connection SHALL be read in the large letters, with whatever is pressed at least 32 pixels of the picture high and wide and nothing cut, whatever they say, in Spanish and in English, from the title and in a run. On a computer with "Normal" they SHALL stay as their scenes draw them; with "Grande" they have a layout of their own ("Menus in large letters on a computer", ui-shell).

#### Scenario: Alone in a run
- **GIVEN** exactly 1 player in a run on a phone, with no network
- **WHEN** they open Ajustes from the pause menu and tap "-" beside the volume
- **THEN** the volume goes down one step, its cells show it, and "Volver" is in sight

#### Scenario: The longest reason
- **WHEN** joining fails for any reason the game knows
- **THEN** all of its line is in the window, and "Conectar" and "Volver" are still in it

#### Scenario: A computer
- **GIVEN** "Normal" in "Tamaño de la letra"
- **WHEN** Ajustes opens on Windows
- **THEN** its place, its letters and its buttons are the ones they were

#### Scenario: The ends of a volume
- **WHEN** a finger lands on the last cell of a volume, or on the lowest pixels of the first
- **THEN** it is 100 % or 10 %, and neither "+", "-" nor the box under it is pressed

### Requirement: The title, the lobby and the pause menu for a finger
On a phone the title SHALL have what is played alone under the left thumb and with others under the right one, and the title, the lobby and the pause menu SHALL have whatever is pressed at least 32 pixels of the picture high and wide, with none over another and nothing cut, however much they hold, in Spanish and in English. On a computer with "Normal" they SHALL stay as their scenes draw them; with "Grande" they have a layout of their own ("Menus in large letters on a computer", ui-shell).

#### Scenario: Alone, out of a run and back
- **GIVEN** exactly 1 player in a run on a phone, with no network
- **WHEN** they tap "Guardar y salir" in the pause menu, answer yes, and tap "Seguir el viaje" on the title
- **THEN** the same run goes on

#### Scenario: Everything at once
- **GIVEN** a player with a run waiting whose game was closed suddenly the last time
- **WHEN** the title opens
- **THEN** the run's line, the goal and what went wrong are read whole, and none of them is over a button

#### Scenario: A computer
- **GIVEN** "Normal" in "Tamaño de la letra"
- **WHEN** the title opens on Windows
- **THEN** its menu is one column where it was, with its hint beside the focused button

### Requirement: The end of a run under a finger
On a phone the run summary SHALL take the whole picture, with its list scrolling under a finger and every button in sight without scrolling, at least 32 pixels high. "Otra vez" and "Volver al inicio" SHALL stand apart from the buttons that open a page. On a computer with "Normal" the summary SHALL stay as its scene draws it; with "Grande" it has a layout of its own ("Menus in large letters on a computer", ui-shell).

#### Scenario: Alone, after a long run
- **GIVEN** exactly 1 player on a phone, with no network, whose run won three prizes and wrote five pages of libreta
- **WHEN** the summary shows
- **THEN** its five buttons are in sight, a finger drags the list to its last line, and a tap on "Tu oficio" opens that window and starts no run

#### Scenario: A guest
- **WHEN** a co-op guest's summary shows on a phone
- **THEN** the list has the whole width, and the way home is under it

### Requirement: The map under fingers
On a phone, the map page SHALL open with all that is known of the island in sight, as near as that allows. One finger SHALL drag it, never past its edge. Two fingers SHALL bring it nearer or farther round what is between them, and "+" and "-" round the middle, from the whole island in sight to 12 pixels a cell. Each cell SHALL always take a whole number of pixels. On a computer with "Normal" the page SHALL be as before; with "Grande" it has a layout of its own ("Menus in large letters on a computer", ui-shell).

#### Scenario: Just landed, exactly 1 player, offline
- **GIVEN** a player alone on a phone who has just landed
- **WHEN** they open the map
- **THEN** the ground they have seen fills the middle of the chart, and "-" shows how much is left

#### Scenario: Two fingers
- **WHEN** two fingers land on the chart and move apart to twice as far
- **THEN** the cells are twice as large, and the place that was between the fingers still is

#### Scenario: A slow finger
- **WHEN** one finger drags the chart by less than a pixel at a time
- **THEN** the chart goes as far as the finger does

### Requirement: The libreta under a finger
On a phone, every word of the libreta SHALL be in large letters, the route's too, with no word over another whatever the run was dealt. Its writing SHALL move under a finger, and each note and the way out SHALL be at least 32 of the picture's pixels high. On a computer with "Normal" the page SHALL be as before; with "Grande" it has a layout of its own ("Menus in large letters on a computer", ui-shell).

#### Scenario: Four islands in, exactly 1 player, offline
- **GIVEN** a player alone on a phone, on the fourth island, who saw the way ahead from a lookout
- **WHEN** they open the libreta
- **THEN** the route shows all six stops and what every fork offers, in large letters and apart

#### Scenario: A note
- **WHEN** they drag the writing up to the notes and tap one
- **THEN** it is in use
