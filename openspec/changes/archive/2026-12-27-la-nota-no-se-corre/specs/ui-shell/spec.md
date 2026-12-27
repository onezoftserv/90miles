## MODIFIED Requirements

### Requirement: A list goes where its highlight goes
In the libreta left and right SHALL bring the note they light into view, so that Enter never changes one the player does not see. Changing a note, or anything written anew on the page meanwhile, SHALL leave the lit note where it is: what is written over it makes the page longer and does not push it down, and with the note further down than what is in view nothing on show moves. When up and down have taken the page away from the lit note, Enter SHALL bring it back into view and change nothing, and the next Enter changes it. A list that scrolls to its end SHALL show its last row whole, with the tails of its letters.

#### Scenario: The notes at the foot of the page
- **GIVEN** exactly 1 player, offline, whose libreta holds notes and does not fit its page
- **WHEN** they open it and press right
- **THEN** the page scrolls to the first note, which is lit

#### Scenario: A note ticked with the keyboard
- **GIVEN** exactly 1 player, offline, with the last note of a long page lit
- **WHEN** they press Enter
- **THEN** the page stays where it is, and the note is lit and shows its tick

#### Scenario: A day written while a note is lit
- **GIVEN** exactly 1 player, offline, with the last note of a long page lit
- **WHEN** a day, an errand or a thing to make is written over the notes
- **THEN** the note is at the same height on the screen, lit

#### Scenario: Solo, scrolled away from the note
- **GIVEN** exactly 1 player, offline, with a note lit who scrolled up until it was out of view
- **WHEN** they press Enter twice
- **THEN** the first press shows the note as it was, and the second ticks it

#### Scenario: The end of the summary
- **GIVEN** a solo run that ended, with a libreta longer than the list
- **WHEN** the player scrolls the summary to its end
- **THEN** a "g" in the last row has its tail
