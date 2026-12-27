## MODIFIED Requirements

### Requirement: Call windows
A loudhailer line, a squad call or a word from a companion ("Word gets round") SHALL show on every peer in a small bordered window of the HUD, in its small font, at its speaker: its words at most 160 px wide and 4 lines tall, the coast guard's own calls at most 3, kept inside the view and clear of the HUD's windows and of any other call on show. It SHALL stand over a speaker who is on the picture, or under, left or right of them where it would lie on a player, a guard or a boat, and keep the side it took until it would lie on somebody there. With no height free over or under them, between a letter and what is being said, it SHALL stand beside what is in the way, at the nearest place a tail's length off it that is clear, and only with no such place cover anything. The calls of a speaker off the picture SHALL have one place, at the top in the middle, under the rows of the day and what hangs from them, with the tail toward the speaker; with the middle full from there to the bottom, they stand beside what fills it by the same rule, and so do those of whoever speaks at sea with no height free. It stays for 1 s plus 1 s per 15 characters, at least 3 s. Every shipped call fits in both languages. A companion who speaks aboard a crossing is seen by that crossing's riders alone, and its window goes under the vessel, out to the side the speaker sits on, pushed further out past the prompt; every other call is seen by the players on the island, and what a companion called out as a vessel left also by whoever left on it, where it was, with no tail (ui-shell "A goodbye is read whole"). A solo player sees every call made where they are.

#### Scenario: The longest call fits
- **GIVEN** every alert, give-up, landing, spot and leaving line of every patrol, in Spanish and in English
- **WHEN** each is laid out in a call window
- **THEN** none takes more than 3 lines, and no companion's word more than 4

#### Scenario: Readable at 1x
- **GIVEN** a solo player at night with the boat's light on them
- **WHEN** the boat starts an alert
- **THEN** the line shows in a window with a dark fill and a 1 px frame, in the HUD's small font, and stays for at least 3 s

#### Scenario: A speaker off screen
- **GIVEN** a solo player whose camera does not show the boat
- **WHEN** the boat gives up its alert
- **THEN** the give-up line shows in a window at the top of the view, in the middle, its tail toward the boat

#### Scenario: Two calls and a note
- **GIVEN** a solo player reading a note under the clock and two boats calling from past the top of the view
- **WHEN** both calls show
- **THEN** neither covers the note, the clock or the other

#### Scenario: Solo, a call at sea
- **GIVEN** a solo player on a raft, the prompt to tie down under it and a companion seated at its west end
- **WHEN** the companion speaks
- **THEN** the window shows under the raft, to the west of the prompt, covering neither the prompt nor the sea ahead

#### Scenario: Solo, the loudhailer beside its boat
- **GIVEN** a solo player on the beach and the dinghy with three guards on the picture, one of whom calls
- **WHEN** the call shows
- **THEN** its window lies on no guard, not on the player and not on the dinghy, and stays on its side until it ends or one of them comes under it

#### Scenario: Solo, a letter above and words below
- **GIVEN** a solo player, offline, with a found letter up under the clock, a line of their own under them and a companion's bubble between the two
- **WHEN** another companion calls out, and there is no height free over them for its window
- **THEN** the window stands to the side, over no word of the letter or of the bubbles, its tail toward whoever called

#### Scenario: Solo, somebody off the picture and the middle full
- **GIVEN** a solo player, offline, with large letters, the goal under the clock, a companion's bubble under that, a line of their own under them, and the name of what they hold over the pockets
- **WHEN** somebody past the top of the picture calls out
- **THEN** the window stands to the side of all that, inside the picture, and every word of it and of the others is read
