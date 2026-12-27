## MODIFIED Requirements

### Requirement: HUD layout
During a run the HUD SHALL keep to a 640×360 budget. The meters sit in one window inside (4,4) to (136,90), 132 wide, Salud first, each row the meter's own 7×7 picture, its label, a 50×7 bar at a fixed x and the value; Salud, Sed, Hambre and Energía always show, Ánimo and Calor only while they are not at rest ("Rows that rest hide"), Calor last, drawn as a thermometer (survival-meters "HUD bars"), and status rows follow only while they apply; the window is as tall as the rows on show. A label turns a steady orange at the warning step (50 or less, heat 50 or more) and a steady alert red at the critical one (25 or less, heat 75 or more), where the bar's outline and value also pulse; the label never pulses. Under the meters window, 2 px below its bottom edge and as wide as it, sits the raft chip while there is a raft ("Raft chip"). One window sits top-centre, centred on the screen, at (206,4) to (434,30): the clock's line and under it the journey's ("Journey row"); while the journey's line is hidden the window closes up to (206,4) to (434,20). The objective row sits under it inside (206,32) to (434,42) (a line that names friends may be wider, with the same middle, and takes a second row where one would reach the meters or the friends' window; what stands under it then stands a row lower), and the weather window to its right from (438,6), 10 px tall and as wide as its words. In co-op, teammates are listed top-right inside x 526 to 636, each with their name, a health bar over a thirst bar and a state word, and a teammate's name and health strip show over their head while health is not full. The bottom band is the inventory's and the centre holds no panel. An open sign note sits top-centre under the clock row, clear of the meters, the teammate list and the centre; the journey row and the objective row yield to it, and to any paper card whose rect reaches into their band. The libreta's paper card sits under the objective row at (200,44), 240 wide, clear of the meters and the teammate list, so both rows stay in view while it is read (under the note label while that shows); while the viewer rides a crossing, whose strip owns that band, it keeps the sign note's place and the rows yield to it. The interact prompt keeps clear of the card. The secret cay's needle sits at (438,20) to (462,44), and the note label at (140,46) to (500,66).

#### Scenario: Solo HUD
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the HUD is shown
- **THEN** it shows the meters, the clock row, the journey row, the objective row and the inventory strip, and no teammate list or quick-chat wheel

#### Scenario: Critical thirst
- **GIVEN** a player whose thirst is 20
- **WHEN** the HUD draws the thirst row
- **THEN** the Sed bar's outline and its value pulse while the label "Sed" is a steady alert red, and the pulse stops once thirst is above 25

#### Scenario: Warning step
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst is 40 and heat 60
- **WHEN** the HUD draws the meters
- **THEN** the labels "Sed" and "Calor" are a steady orange, nothing pulses, and every other label is cream

#### Scenario: Teammate down
- **GIVEN** a co-op run with Papo downed
- **WHEN** a teammate looks at the HUD
- **THEN** Papo's block reads "Cayó" beside his health bar, and his name and health strip show over his head

#### Scenario: The sign note keeps clear
- **GIVEN** a co-op run with three teammates listed and a sign note open showing the longest coast cay line
- **WHEN** the HUD is drawn
- **THEN** the note's rectangle overlaps none of the meters, the clock row, the teammate list, the inventory band or the centre, and the journey row and the objective row are hidden while the note is open

#### Scenario: The meters stay in their corner
- **GIVEN** a solo run, offline, with exactly 1 player who bleeds and has sunstroke, with Ánimo at 40
- **WHEN** the HUD is drawn
- **THEN** the meters window with its six meter rows and its "Insolación" and "Sangrando" rows lies inside (4,4) to (136,90), with Salud as its first row, and left of x 140, where the note label starts

#### Scenario: The rows under the clock
- **GIVEN** a solo run, offline, with exactly 1 player on the sandbar
- **WHEN** the HUD is drawn
- **THEN** the clock's line and the journey's share one window at (206,4) to (434,30), its middle the screen's, the objective row lies inside (206,32) to (434,42) centred under it, and neither overlaps the meters, the weather window, the needle's place, the note label, the teammate list's place or the crossing's strip

#### Scenario: The longest teammate block
- **GIVEN** a host with three clients, one named with 16 characters whose client is disconnected
- **WHEN** the host's HUD is drawn
- **THEN** the teammate list lies inside x 526 to 636 and y 4 to 90, shows that whole name and "Sin conexión", and overlaps neither the clock row, the objective row, the needle's place nor the sign note's place

#### Scenario: The top band holds together
- **GIVEN** a solo run, offline, with exactly 1 player in a squall carrying the broken compass, with the objective row showing its longest line in Spanish and in English
- **WHEN** the HUD is drawn
- **THEN** the meters window, the clock row, the objective row, the weather window, the needle and the note label's place overlap none of each other, nor the teammate list's place (x 526 to 636), nor the crossing strip's places ((220,68) to (420,80) and (160,81) to (480,91))

### Requirement: Objective row
The objective row SHALL name the local player's current goal in the session's language ("Objective while building the raft", "Objective at launch and at sea"), in a line that fits, inside (206,32) to (434,42) (one that names friends may be wider, with the same middle, and is read in two rows, all of its words shown, where one would reach the meters or the friends' window, or in three when three friends with long names have all lost their connection: what stands under the row then stands as much lower, also what was already on show), beside a small flag, and be hidden when no goal applies, while a sign note is open or a paper card shows in its place, while a screen is over the run and while the run summary shows. It reads only synced state, so a client's row follows the host's. Drawing only. With exactly 1 player, offline, the run can be won by following the row alone.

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

#### Scenario: Three names, one of them gone
- **GIVEN** a party of four with names of up to 16 letters, one of them already across, with "Normal" or with "Grande", and a note on show
- **WHEN** one of the three they wait for loses their connection
- **THEN** the goal is read whole in two rows, clear of the meters and of the friends' window, and the note stands under it

### Requirement: Large letters reach the run's windows
With "Grande" the windows that stand on the run's screen SHALL be read in the 16 px letters: the meters, the statuses and the word beside a row; the day, its part and the time left; the goal; the weather; each friend's name, need and errand; the raft; the companions; the names over heads, on plates and beside arrows; what a change gives or takes; the weight; a boss's name and line; the sea's bar; the rest window; what the dead can do; and the call to whoever left the keyboard. A goal too long for the room between the meters and the friends, as one that names three friends, is read in the small ones, and in two rows of them where one is still too wide. So are a friend's name, and what is said of that friend, that do not fit their window, and a raft's name and number that do not fit their row ("Almendrón 160/160"). How many of a thing a slot holds SHALL be drawn twice as large, with its picture still seen. Every window SHALL stay in its corner with its words whole and none over another, in Spanish and in English, with every meter and status on show, three friends and a squall. The places that "HUD layout" gives are those of "Normal"; with "Grande" the meters keep their 132 px of width and grow down, the clock's window goes from x 232 to 408 with the day's strip under its words, the compass stands beside it, the weather starts at x 436 in rows of at most 77 px, so its window ends before the friends', which starts at x 522, and of at most 90 px with no friends' window beside it, so that no weather, tide or norte takes more than two. A goal ends before a weather that takes two rows, without reaching the meters; beside a goal that has no room for that, the weather is read in one row of small letters. The word beside a row waits, whole, while a boss's window, the goal, what is written at sea or the flag that a danger hangs at its end lies on its place. A sign opens under the clock's window. On a phone's glass the bag keeps the size it has there, with either letters. The miles of the journey are then in the libreta. With "Normal" every window is as "HUD layout" and "Objective row" say, and a change of the setting inside a run applies at once. Solo: the same.

#### Scenario: Solo, everything on show
- **GIVEN** exactly 1 player, offline, with "Grande", in a squall, hot, wet, bleeding and with a compass, in Spanish or in English
- **WHEN** the run shows
- **THEN** the meters, the clock, the compass, the goal and the weather read in large letters, inside the view and clear of each other

#### Scenario: Solo, every hour
- **GIVEN** exactly 1 player, offline, with "Grande"
- **WHEN** any part of any day shows, in Spanish or in English
- **THEN** the day, its part and the time left are whole in the clock's window

#### Scenario: Three friends
- **GIVEN** a party of four with long names, one of them with "Grande"
- **WHEN** a friend is disconnected
- **THEN** on that screen the three friends' names and what is wrong with each are read whole, and the weather beside them is clear of them

#### Scenario: Solo, before a boss
- **GIVEN** exactly 1 player, offline, with "Grande", who runs from El Tigre with its window on show
- **WHEN** Energía falls
- **THEN** the word beside it waits, and no half of it shows beside the boss's window

#### Scenario: Back to normal, solo
- **GIVEN** exactly 1 player in a run with "Grande"
- **WHEN** they pick "Normal"
- **THEN** every window is in the place and the size it had before

#### Scenario: Solo, alone on the buoy
- **GIVEN** exactly 1 player, offline, with "Grande", on the last island in its buoy form
- **WHEN** the weather's window reads "Marejada en la orilla 2:30"
- **THEN** it takes two rows, in a window no taller than they are

#### Scenario: A long goal beside the norte
- **GIVEN** a party of four with "Grande", under a "Norte nublado", one of them across and waiting for three friends with long names
- **WHEN** the goal names them
- **THEN** the norte is read in one row of small letters, and the goal is clear of it, of the meters and of the friends' window

#### Scenario: Solo, an order to row left at noon
- **GIVEN** exactly 1 player, offline, at sea with "Grande", with "al sol" beside Calor
- **WHEN** a danger's flag hangs over that word's place
- **THEN** the word waits until the flag is gone
