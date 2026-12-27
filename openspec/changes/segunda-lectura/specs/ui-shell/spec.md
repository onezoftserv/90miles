## MODIFIED Requirements

### Requirement: Objective row
The objective row SHALL name the local player's current goal in the session's language ("Objective while building the raft", "Objective at launch and at sea"), in a line that fits, inside (206,32) to (434,42) (one that names friends may be wider, with the same middle, and is read in two rows, all of its words shown, where one would reach the meters or the friends' window: what stands under the row then stands a row lower), beside a small flag, and be hidden when no goal applies, while a sign note is open or a paper card shows in its place, while a screen is over the run and while the run summary shows. It reads only synced state, so a client's row follows the host's. Drawing only. With exactly 1 player, offline, the run can be won by following the row alone.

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
- **GIVEN** a party of four with names of up to 16 letters, one of them already across, with "Normal" or with "Grande"
- **WHEN** one of the three they wait for loses their connection and a note shows
- **THEN** the goal is read whole in two rows, clear of the meters and of the friends' window, and the note stands under it

### Requirement: Large letters reach the run's windows
With "Grande" the windows that stand on the run's screen SHALL be read in the 16 px letters: the meters, the statuses and the word beside a row; the day, its part and the time left; the goal; the weather; each friend's name, need and errand; the raft; the companions; the names over heads, on plates and beside arrows; what a change gives or takes; the weight; a boss's name and line; the sea's bar; the rest window; what the dead can do; and the call to whoever left the keyboard. A goal too long for the room between the meters and the friends, as one that names three friends, is read in the small ones, and in two rows of them where one is still too wide. So are a friend's name, and what is said of that friend, that do not fit their window, and a raft's name and number that do not fit their row ("Almendrón 160/160"). How many of a thing a slot holds SHALL be drawn twice as large, with its picture still seen. Every window SHALL stay in its corner with its words whole and none over another, in Spanish and in English, with every meter and status on show, three friends and a squall. The places that "HUD layout" gives are those of "Normal"; with "Grande" the meters keep their 132 px of width and grow down, the clock's window goes from x 232 to 408 with the day's strip under its words, the compass stands beside it, the weather starts at x 436 in rows of at most 77 px, so its window ends before the friends', which starts at x 522, and of at most 90 px with no friends' window beside it, so that no weather, tide or norte takes more than two. A goal ends before a weather that takes two rows, without reaching the meters; beside a goal that has no room for that, the weather is read in one row of small letters. The word beside a row waits, whole, while a boss's window, the goal, what is written at sea or the flag that a danger hangs at its end lies on its place. A sign opens under the clock's window. On a phone's glass the bag keeps the size it has there, with either letters. The miles of the journey are then in the libreta. With "Normal" every window is as it was, and a change of the setting inside a run applies at once. Solo: the same.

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
