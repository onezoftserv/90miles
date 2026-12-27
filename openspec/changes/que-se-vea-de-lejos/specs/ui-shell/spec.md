## MODIFIED Requirements

### Requirement: Large text
With "Grande" the words read in a run SHALL be drawn with 16 px letters: talk and scene cards, signs and found texts, the libreta's card, notes, notices, prompts and speech bubbles in rows 16 px apart, and the item card, the crafting list and the trade, choice, dominoes, locker and set-piece panels in rows 15 px apart, with the item line over the slots as tall as its letters. Each window grows to hold its text, stays clear of the meters, the clock, the notice row and the slots, and no word is lost. The item card and the crafting list read over the libreta's card. The halves of the domino padlock are twice as large. The sky panel's picture and the menus keep their size; the run's own windows are in "Large letters reach the run's windows". Solo: the same.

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

## ADDED Requirements

### Requirement: Large letters reach the run's windows
With "Grande" the windows that stand on the run's screen SHALL be read in the 16 px letters: the meters, the statuses and the word beside a row; the day, its part and the time left; the goal; the weather; each friend's name, need and errand; the raft; the companions; the names over heads, on plates and beside arrows; what a change gives or takes; the weight; a boss's name and line; the sea's bar; the rest window; what the dead can do; and the call to whoever left the keyboard. A goal too long for the room between the meters and the friends, as one that names three friends, is read in the small ones. How many of a thing a slot holds SHALL be drawn twice as large, with its picture still seen. Every window SHALL stay in its corner with its words whole and none over another, in Spanish and in English, with every meter and status on show, three friends and a squall. The places that "HUD layout" gives are those of "Normal"; with "Grande" the meters keep their 132 px of width and grow down, the clock's window goes from x 232 to 408 with the day's strip under its words, the compass stands beside it, the weather starts at x 436 in rows of at most 77 px, so its window ends before the friends', which starts at x 522. A goal ends before a weather that takes two rows. The word beside a row waits, whole, while a boss's window, the goal or what is written at sea lies on its place. A sign opens under the clock's window. On a phone's glass the bag keeps the size it has there, with either letters. The miles of the journey are then in the libreta. With "Normal" every window is as it was, and a change of the setting inside a run applies at once. Solo: the same.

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
- **THEN** on that screen the three friends' names and what is wrong with each are read, the names cut only at the window's edge, and the weather beside them is clear of them

#### Scenario: Solo, before a boss
- **GIVEN** exactly 1 player, offline, with "Grande", who runs from El Tigre with its window on show
- **WHEN** Energía falls
- **THEN** the word beside it waits, and no half of it shows beside the boss's window

#### Scenario: Back to normal, solo
- **GIVEN** exactly 1 player in a run with "Grande"
- **WHEN** they pick "Normal"
- **THEN** every window is in the place and the size it had before

### Requirement: The meters make room for an open window
With "Grande", while a window the player opened (the crafting list, a trade, the raft's locker) would stand over a row of the meters, the meters SHALL be in the small letters, which leaves seven rows in sight over the tallest of those windows, and in the large ones again once it closes. Solo: the same.

#### Scenario: Solo, at the bench
- **GIVEN** exactly 1 player, offline, with "Grande", hot, wet and bleeding, with Ánimo at rest
- **WHEN** they open the crafting list
- **THEN** every meter and status is in sight over it
- **WHEN** they close it
- **THEN** the meters are in large letters again

### Requirement: What warns is seen across a room
The bar under a soldier's eye, the bars of a rope pulled together and of the trolling line, and the Músico's beats SHALL be at least 3 pixels of the picture tall, and the tide's mark SHALL be as tall as the clock's window, with pips 3 pixels tall and an arrow with a stem, whatever the size of the letters. Solo: the same.

#### Scenario: Solo, seen by a soldier
- **GIVEN** exactly 1 player, offline, in a soldier's sight
- **WHEN** the eye shows over them
- **THEN** the bar under it is 3 pixels tall and fills with how much of them has been seen
