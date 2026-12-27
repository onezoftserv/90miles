## MODIFIED Requirements

### Requirement: Words for a phone
On a phone played with fingers no menu line and no HUD line that can be shown SHALL name a key, a keyboard, a gamepad, a mouse or this computer, or a button that the glass has not, in Spanish or in English; nor SHALL the reason why a connection failed. With a gamepad or keys in hand the lines of play and "Controles" SHALL name theirs. A computer SHALL read the same lines as before.

#### Scenario: Asleep
- **WHEN** a player on a phone sleeps, alone
- **THEN** the line says to tap to get up, and a tap anywhere does it without pressing what is under the finger, also where the thumb rests; the menu and the map open with the player asleep

#### Scenario: A trade with a gamepad
- **GIVEN** exactly 1 player on a phone with a gamepad in hand
- **WHEN** a trade opens
- **THEN** the line on what is held out names the gamepad's buttons and nothing to tap

#### Scenario: Nobody answers
- **WHEN** a phone cannot join, and nobody has answered
- **THEN** the join screen speaks of the same Wi-Fi first, and of Windows only for a host on a computer

#### Scenario: The first run, alone
- **GIVEN** exactly 1 player on a phone's glass, on their first run
- **WHEN** the page on how to play opens
- **THEN** it says that past the ring one runs, and that one tap works while "one press instead of holding" is on, and every button it names is on the glass

#### Scenario: The bag under an open list, one player
- **GIVEN** exactly 1 player on a phone's glass with a coconut picked in the bag
- **WHEN** they open the crafting list
- **THEN** the line over the bag says "Coco" and names no button, and the buttons are back in it when the list closes

### Requirement: Fingers press the game's own screens
A finger that lands on no control SHALL act as a pointer on the picture, and a tap up to 14 of the picture's pixels beside a button SHALL press it, but on the cells of a volume, which take the finger that is on them. A button that cannot be pressed now SHALL take the taps on it and do nothing, and one that a window covers SHALL take none. A tap beside an open list SHALL only close it. Choosing an oficio or a recipe SHALL take two taps, the first of which shows it. The phone's keyboard SHALL come only when a text field is tapped.

#### Scenario: Reading before choosing
- **WHEN** a player taps an oficio that is not the one they have
- **THEN** its story shows and the heading says to tap again, and only the second tap starts the run

### Requirement: Back from a call
A phone that was away from a friend's game for 8 s or more SHALL join it again by itself, once, into the same body if it still waits, and SHALL say how it goes. If it has heard that the host's phone is away too, it SHALL wait with the others and join once the host is back; if it has not, it tries once, and the join screen says that the host does not answer, with the address written. One that was away for less SHALL go on with the same connection. Pulling down the notices SHALL NOT count as leaving.

#### Scenario: A minute away
- **WHEN** a friend's phone comes back after a minute
- **THEN** it is in the run again with nothing pressed

#### Scenario: The host has closed the game meanwhile
- **WHEN** it cannot get in
- **THEN** the join screen says so, with the address written, and nothing is tried again by itself; when the phone has heard that the run is kept for another day, or given up, the window that says it stays and nothing is tried at all

#### Scenario: Two phones away at once
- **GIVEN** a host and a friend, both on phones: the host looks at a message, and then the friend at another
- **WHEN** the friend comes back first, after a minute
- **THEN** they are still in the run or the lobby, under the window that says who is awaited, and in it again once the host is back

### Requirement: Cards go on with a tap
On a phone, a tap on a talk's or the capture's card SHALL go on as interact does, and a tap on a note SHALL close it. A window SHALL take no tap in its first 0.4 seconds.

#### Scenario: Tapping through a talk
- **WHEN** the last line of a talk gives way to a question under a tapping finger
- **THEN** that tap answers nothing

#### Scenario: The capture's card, one player, either hand
- **GIVEN** exactly 1 player on a phone's glass whose capture is playing
- **WHEN** they tap the portrait, the arrow or the picture of the button
- **THEN** it goes on, with the stick at the left and with the stick at the right

### Requirement: Buttons off what is read
On a phone with no bars beside the picture, no button SHALL cover the bag, its weight, the item's line, the rows of a run's window or an arrow that points off the screen.

#### Scenario: The raft is to the right
- **WHEN** the raft is off the right edge of a 16:9 phone
- **THEN** the arrow that points at it stands beside the buttons, not under them

#### Scenario: A long note on a recipe, one player
- **GIVEN** exactly 1 player at the bench on a 16:9 phone with large letters
- **WHEN** any recipe is highlighted, in Spanish or in English
- **THEN** its note ends before the back button

### Requirement: Settings, joining and credits for a finger
On a phone Ajustes, Sonido, Comodidad, Unirse, the credits and the lost connection SHALL be read in the large letters, with whatever is pressed at least 32 pixels of the picture high and wide and nothing cut, whatever they say, in Spanish and in English, from the title and in a run. On a computer they SHALL stay as their scenes draw them.

#### Scenario: Alone in a run
- **GIVEN** exactly 1 player in a run on a phone, with no network
- **WHEN** they open Ajustes from the pause menu and tap "-" beside the volume
- **THEN** the volume goes down one step, its cells show it, and "Volver" is in sight

#### Scenario: The longest reason
- **WHEN** joining fails for any reason the game knows
- **THEN** all of its line is in the window, and "Conectar" and "Volver" are still in it

#### Scenario: A computer
- **WHEN** Ajustes opens on Windows
- **THEN** its place, its letters and its buttons are the ones they were

#### Scenario: The ends of a volume
- **WHEN** a finger lands on the last cell of a volume, or on the lowest pixels of the first
- **THEN** it is 100 % or 10 %, and neither "+", "-" nor the box under it is pressed
