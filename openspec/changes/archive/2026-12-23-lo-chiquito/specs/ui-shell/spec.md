## ADDED Requirements

### Requirement: The night over the sky window
Behind the stars of the sky panel the night SHALL be drawn in the master palette, darker toward the top, with the Milky Way where it truly lies among them, so that it turns round Polaris with them and goes under the sea with them, and with their glints on the sea below the horizon. The panel SHALL be as tall as the sky and the rows of words it holds, at both sizes of letters, and name its keys as keys. Nothing in it is a star that can be picked. The same with exactly 1 player, offline.

#### Scenario: Alone with her charts
- **GIVEN** exactly 1 player, offline, with the panel open from her charts
- **WHEN** the sky turns
- **THEN** the Milky Way has turned as much as the stars it lies among

### Requirement: A bark in writing
A dog's bark SHALL show its word in the game's own letters on a dark plate over the dog, about its middle, on every peer that sees it, so it reads on sand, on grass and on water. A solo player sees it the same.

#### Scenario: The stray dog barks on the beach
- **GIVEN** exactly 1 player, offline, near the stray dog on the sand
- **WHEN** it barks
- **THEN** "¡JAU!" stands whole on its plate over the dog

### Requirement: Rows that break where a thing ends
When a line of the HUD takes more than one row, a short aside in brackets such as "(+6 útil)" SHALL stay on one row, and no row SHALL start with the dot that parts two things.

#### Scenario: A coconut when hardly thirsty
- **GIVEN** exactly 1 player, offline, with large letters, who drinks a coconut that gives several things
- **WHEN** the notice of what it gave takes two rows
- **THEN** each "(+0 útil)" is whole on its row and neither row starts with "·"

## MODIFIED Requirements

### Requirement: Companion badges
The run HUD SHALL show one badge for each NPC travelling with the party, up to the tuning's limit, stacked in the left column under the raft chip (under the meters window while there is no chip) at the meters window's width, wider only when its need would not show whole, and never past the notes' column. A badge SHALL be a HUD window of the window kit showing the companion's own head, cut from the figure they stand on the island with, their name, a health bar over a row that holds a thirst bar and a hunger bar side by side (thirst on the left half, hunger on the right, each bar shaded with the ramp of the player's own Salud, Sed or Hambre and drawn over the window), and the one line of what they need now. A companion with no meters shows no bars; one who is gone shows the head and the name greyed and the tuning's line, with no bars and no count. With no companion the badges are hidden. The badges SHALL hide while a screen is over the run, SHALL lie inside the 640×360 view, SHALL NOT overlap the meters window, the raft chip, the clock, the notice row or the inventory strip, and SHALL be kept clear of by the interact prompt as any HUD window. They SHALL read what this peer holds and write nothing. A solo player's HUD shows them the same.

#### Scenario: One companion, solo
- **GIVEN** one offline player and an NPC travelling with them at full health, thirst and hunger
- **WHEN** the HUD refreshes
- **THEN** one badge shows the NPC's head and name, three full bars and no need

#### Scenario: A thirsty companion
- **GIVEN** a companion whose thirst is at or under the tuning's line
- **WHEN** the HUD refreshes
- **THEN** the badge's need reads "Tiene sed" in the need colour

#### Scenario: A hungry companion
- **GIVEN** a companion at full thirst whose hunger is at or under the tuning's hunger line
- **WHEN** the HUD refreshes
- **THEN** the badge's need reads "Tiene hambre" and its hunger bar is under a third full

#### Scenario: More than the budget
- **GIVEN** four NPCs travelling with the party and a limit of three
- **WHEN** the HUD refreshes
- **THEN** three badges show, one under the other, clear of every other window

#### Scenario: Nobody travels with the party
- **GIVEN** a run with no companion
- **WHEN** the HUD refreshes
- **THEN** no badge shows

#### Scenario: A companion's node is freed
- **GIVEN** a badge on show
- **WHEN** the companion's node, or the whole session, is freed
- **THEN** the badge goes at the next refresh and nothing errors

#### Scenario: A long need shows whole
- **GIVEN** one offline player with a companion who needs a full night
- **WHEN** the HUD refreshes
- **THEN** the badge is wide enough to show "Necesita una noche" beside the bars

### Requirement: Changing keys and buttons
The Controles card SHALL offer "Cambiar teclas" on the title and in the run menu: a list of the actions with their key and their gamepad button, each drawn as a key, under the headings "Teclado" and "Mando", which stay while the list scrolls. The one that waits for its new input SHALL be drawn pressed down and yellow. Choosing one and pressing another input SHALL change it at once, on this install only, and keep it across launches. Every key the HUD names SHALL be the chosen one. "Restablecer" SHALL bring back the game's own.

#### Scenario: A new key
- **GIVEN** exactly 1 player, offline, in "Cambiar teclas" from the title
- **WHEN** they choose "Interactuar" and press T
- **THEN** T interacts and E no longer does, prompts read "[T]", and it is still so after the game starts again

#### Scenario: Co-op
- **GIVEN** a host with a client in a run
- **WHEN** the client changes a key in the run menu
- **THEN** only the client's own keys change, and the run goes on meanwhile

### Requirement: Los aparecidos
While the local player is hallucinating, alive, not downed and no screen is over the run, their client SHALL draw at most one phantom at a time, chosen by a pure function of the run seed, that player's peer id and the clock (8 s slots, about 6 in 10 holding one): a still person in three pale tones at the edge of the view, seen through and with legs that come apart above the ground, or a dark head and shoulders if that spot is water (3 to 6 s, fading in and out), the same person each time that slot is asked for; the raft-site arrow flickering where the real arrow would sit (0.8 to 1.6 s); or a patrol chip's outline blinking on the horizon band (0.8 to 1.6 s). A figure SHALL fade away when the player comes within 72 px of where it stands and not return in its slot, and every phantom goes when the player stops hallucinating. Phantoms are never sent to any peer, never added to the run's scene, and nothing in the simulation reads them: no meter, position, inventory, creature or patrol changes because one was shown or dispelled. They are never a pick-up, a named person, a voice with words or a count of anything. With "Reducir destellos" on, the false marks do not blink. One offline player sees them by the same rules.

#### Scenario: Solo figure
- **GIVEN** one offline player with morale 10 in a run whose schedule holds a figure in some slot
- **WHEN** the clock reaches that figure's start
- **THEN** it stands at the player's position plus the slot's offset, fades in to full within 1 s, and is gone after its end

#### Scenario: Walking up to it
- **GIVEN** the same figure at full
- **WHEN** the player moves to 71 px from it
- **THEN** it fades out within 1 s, does not come back in that slot, and the player's morale has not changed

#### Scenario: Ánimo recovers
- **GIVEN** a solo player with morale 15 looking at a figure
- **WHEN** they light two fires
- **THEN** after the second they are not hallucinating and the figure fades away

#### Scenario: The same run, the same phantoms
- **GIVEN** run seed 1 and the solo player
- **WHEN** the first 12 slots are asked for twice
- **THEN** both answers are the same, and another peer id or run seed gives another answer

#### Scenario: Nothing in the run changes
- **GIVEN** a solo player seeing things
- **WHEN** 120 s of phantoms are drawn
- **THEN** the body's position, health, energy, thirst and statuses and the session's children are as they were

### Requirement: Apuntes
While this peer's own player is in play, on their feet, and either standing still or moving crouched or crawling, a creature within sight (9 tiles; 18 for the patrol boat) that is not on to anyone SHALL count as watched: its synced brain state is none of its note's aware or away states, a kind that stirs is calm, and for the patrol boat and its soldiers the player's own open eye is shut. A scrap of the libreta SHALL stand over a watched creature with a pencil that writes a line across it as the seconds pass, under any speech bubble, so it is not taken for the creature's health. After 10 unbroken seconds of watching a kind, its handwritten entry (one per creature kind, Spanish and English) SHALL be written in this peer's libreta as one more line, shown as any line is, once per kind a run; a frame in which the kind is not watched starts its count again. Notes last the run and are never sent to another peer. A note SHALL be "in use" when written while fewer than 3 are; the libreta page SHALL list every note under the lines with what it gives and a mark while in use. What a note says and what it marks SHALL be the creature's own states: the border guard is marked while he walks straight to a point and while he searches it, never on his round; the night crab is marked while it is about to pinch someone and while it chases, never while it only goes for food on the ground. A press on the page SHALL put it in use or take it out, a fourth taking the place of the one longest in use. With exactly one player, offline, all of this is the same.

#### Scenario: Solo, ten seconds of watching a crab
- **GIVEN** exactly one offline player standing still 3 tiles from a crab that wanders
- **WHEN** 10 s pass
- **THEN** the libreta holds the crab's entry ("El cangrejo de noche va pa' la comida que dejaste tirá…"), the note is in use, and further watching writes nothing more

#### Scenario: A break starts the count again
- **GIVEN** a player who has watched a crab for 6 s
- **WHEN** they walk upright for a moment, then stand still again for 6 s
- **THEN** nothing is written yet; 4 s later it is

#### Scenario: The patrol with the eye open
- **GIVEN** a player standing still 3 tiles from a border guard, with their open eye showing
- **WHEN** 10 s pass
- **THEN** nothing is written; with the eye shut for 10 s the guard's entry is

#### Scenario: The page chooses which three
- **GIVEN** a player with four notes, the first three in use
- **WHEN** they press the fourth on the libreta page
- **THEN** it is in use and the first is not, and the heading reads "Apuntes · 3 de 3 en uso"

#### Scenario: Solo, the guard walks to the fire
- **GIVEN** one offline player with the guard's note in use, and a guard who has lost them 10 tiles off
- **WHEN** he walks to that place, searches it and goes back to his round
- **THEN** he is marked from his first step to the end of the search, and not after

#### Scenario: Solo, the crab and the bag
- **GIVEN** one offline player at night with raw fish in the bag, 6 tiles from a crab
- **WHEN** they stay there, then lay food on the ground, then stand beside the crab
- **THEN** the crab wanders, then goes for the food, and is marked only once it raises its claws at them
