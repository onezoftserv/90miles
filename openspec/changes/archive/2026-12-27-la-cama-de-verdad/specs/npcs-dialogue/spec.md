## MODIFIED Requirements

### Requirement: Talking to a standing NPC
A standing NPC SHALL have a talk point with a held interact of 0.5 s whose prompt reads the NPC's own prompt line with its name ("[E] Hablar con Ramón"). The hold is the host's interaction; when it completes, the host SHALL choose the lines and send them only to the player who talked. That player's HUD SHALL show the talk panel: the capture scene's card with the NPC's figure as the portrait, its name, and the line in the player's language revealed at 40 characters a second. A line stays for the capture scene's hold (1 s plus 1 s per 15 characters of the Spanish text, never less than its reveal plus 2 s) and then gives way to the next; an interact press shows the whole line, and a press on a whole line goes to the next. The panel SHALL close after the last line, on a pause press, when the player is more than 3 tiles from the NPC (from the nearest of its people, for a camp: "A camp answers at any of its people"), is hit (2 health or more at once), goes down, dies or leaves, when a screen or the capture scene takes the HUD, or when the NPC goes. The panel SHALL never pause or block the run; while it is open, and until interact is released after it closes, the player's intent carries no interact press and the interact prompt is hidden. Nobody else sees the panel. Every line SHALL have Spanish and English and wrap to at most 4 lines of the panel in both.

#### Scenario: Solo, the prompt and the hold
- GIVEN a 1-player offline run on island 3
- WHEN the player stands half a tile from Ramón
- THEN the prompt reads "[E] Hablar con Ramón", half the hold says nothing, and the full hold opens the panel on his first line with the tree not paused

#### Scenario: Solo, pacing
- GIVEN the panel showing a line
- WHEN 0.1 s pass, then the player presses interact twice
- THEN 4 characters show, then the whole line, then the next line

#### Scenario: Solo, walking away
- GIVEN the panel open
- WHEN the player moves more than 3 tiles from Ramón
- THEN the panel closes

#### Scenario: Only the talker hears
- GIVEN a host and a client on island 3 (with 1 player the panel is on that player's HUD)
- WHEN the client's player completes the hold
- THEN the panel opens on the client's HUD with his first line and the host's HUD shows none

#### Scenario: Solo, a crab in the middle of it
- GIVEN the panel open and a 1-player offline run
- WHEN a crab pinches the player
- THEN the panel closes, and it stays open under a thirst that takes health slowly
