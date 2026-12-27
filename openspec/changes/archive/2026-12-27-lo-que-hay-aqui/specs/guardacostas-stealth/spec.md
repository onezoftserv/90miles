## MODIFIED Requirements

### Requirement: Call windows
A loudhailer line, a squad call or a word from a companion ("Word gets round") SHALL show on every peer in a small bordered window of the HUD, in its small font, over its speaker: its words at most 160 px wide and 4 lines tall, the coast guard's own calls at most 3, kept inside the view and clear of the HUD's windows and of any other call on show, pointing at a speaker who is off screen from the nearest edge. It stays for 1 s plus 1 s per 15 characters, at least 3 s. Every shipped call fits in both languages. A companion who speaks aboard a crossing is seen by that crossing's riders alone, and its window goes under the vessel, out to the side the speaker sits on, pushed further out past the prompt; every other call is seen by the players on the island, and what a companion called out as a vessel left also by whoever left on it, with no tail (ui-shell "A goodbye is read whole"). A solo player sees every call made where they are.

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
- **THEN** the give-up line shows in a window at the view's edge nearest the boat, pointing toward it

#### Scenario: Two calls and a note
- **GIVEN** a solo player reading a note under the clock and two boats calling from past the top of the view
- **WHEN** both calls show
- **THEN** neither covers the note, the clock or the other

#### Scenario: Solo, a call at sea
- **GIVEN** a solo player on a raft, the prompt to tie down under it and a companion seated at its west end
- **WHEN** the companion speaks
- **THEN** the window shows under the raft, to the west of the prompt, covering neither the prompt nor the sea ahead
