## ADDED Requirements

### Requirement: A camp answers at any of its people
The talk point of a standing NPC with mates (a balseros camp) SHALL answer within reach of the one who talks and of each mate who stands in their own place, with the prompt over the nearest of them. Whatever ends the talk, a choice or a trade for being too far away is measured to the nearest of them too, and the player's figure looks at that one. A mate who is out gathering answers nowhere, and neither does the place they left, on the screen of a player who joined meanwhile too. What does not fit in the bag is left by that one, and what does flies from them. No mate SHALL set out while a living player is within `player_gap_tiles` of their place; another one goes instead. The pile keeps its own point. An NPC who stands alone answers from their own spot. Solo the same.

#### Scenario: Solo walks up to the other one
- **GIVEN** one offline player on the coast cay with a camp of two, the mate two tiles or more from the one who talks
- **WHEN** they stand on the mate's far side and hold interact
- **THEN** the prompt "[E] Hablar con los balseros" was over the mate, the talk opens and stays open, and what they have is traded for from there

#### Scenario: Solo, nobody there
- **GIVEN** one offline player at the place of a mate who has gone for a coconut, out of the others' reach
- **WHEN** the prompt is worked out
- **THEN** nobody is offered to talk to, and once the mate is back they are

#### Scenario: Solo, nobody walks off
- **GIVEN** one offline player beside a mate whose turn it is to gather
- **WHEN** the time to set out comes
- **THEN** the mate stays; another one goes if there is one, and otherwise they set out once the player is more than 3 tiles away

#### Scenario: Solo, a full bag
- **GIVEN** one offline player with no room in the bag, beside a mate two tiles or more from the one who talks
- **WHEN** they swap for an inner tube there
- **THEN** it lies at that mate's feet

#### Scenario: Joining while one is out
- **GIVEN** a host on the coast cay with a mate out for a coconut
- **WHEN** another player joins
- **THEN** on their screen the mate is where the host has it, and the place it left offers no talk

#### Scenario: Somebody alone
- **GIVEN** an NPC with no mates
- **WHEN** a player stands near them
- **THEN** they answer within the usual reach of their own spot

## MODIFIED Requirements

### Requirement: The other balseros compete
By day, every 45 s, one mate SHALL walk to the nearest coconut on a palm or piece of driftwood the island laid, within 24 tiles, take one unit if it is still there, and carry it to the pile. They SHALL take at most 3 units of each a stay, never a palm's last coconut, never from the last 3 of an item lying for each player of the party, never a thing a player laid down, and never one within 3 tiles of a living player. A mate with a living player within 3 tiles of their place SHALL stay, and the next one goes instead; with a player beside each, whoever may go first goes once a player leaves.

#### Scenario: A mate takes driftwood
- **GIVEN** one offline player far from a piece of driftwood the island laid, by day
- **WHEN** a mate's walk reaches it
- **THEN** that pick-up has one unit less and, once the mate is back, the pile one more

#### Scenario: What a player laid down is the player's
- **GIVEN** one offline player who dropped driftwood on the sand
- **WHEN** the mates look for driftwood
- **THEN** they never take it

#### Scenario: Standing by it keeps it
- **GIVEN** one offline player standing within 3 tiles of a piece of driftwood
- **WHEN** a mate reaches it
- **THEN** the mate goes back with nothing

### Requirement: Talking to a standing NPC
A standing NPC SHALL have a talk point with a held interact of 0.5 s whose prompt reads the NPC's own prompt line with its name ("[E] Hablar con Ramón"). The hold is the host's interaction; when it completes, the host SHALL choose the lines and send them only to the player who talked. That player's HUD SHALL show the talk panel: the capture scene's card with the NPC's figure as the portrait, its name, and the line in the player's language revealed at 40 characters a second. A line stays for the capture scene's hold (1 s plus 1 s per 15 characters of the Spanish text, never less than its reveal plus 2 s) and then gives way to the next; an interact press shows the whole line, and a press on a whole line goes to the next. The panel SHALL close after the last line, on a pause press, when the player is more than 3 tiles from the NPC (from the nearest of its people, for a camp: "A camp answers at any of its people"), goes down, dies or leaves, when a screen or the capture scene takes the HUD, or when the NPC goes. The panel SHALL never pause or block the run; while it is open, and until interact is released after it closes, the player's intent carries no interact press and the interact prompt is hidden. Nobody else sees the panel. Every line SHALL have Spanish and English and wrap to at most 4 lines of the panel in both.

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

### Requirement: Choices in a talk
A dialogue state MAY end with one to three choices, each with words in Spanish and English, conditions, effects and the state whose lines follow. When a talk with a standing NPC runs to its last line on the peer of the player who talked, and the state that holds that line has choices whose conditions hold for that player, a choice panel SHALL open on that player's HUD at the NPC: the NPC's portrait and name, one row per choice, and the keys, in a window as wide as its words centred where the talk's card stood. Up and down move the highlight, interact asks the host for the highlighted choice, pause closes the panel and picks nothing; it also closes as the trade panel does (out of reach, downed, the HUD taken). The host SHALL accept the ask only from a player who can act, has met the NPC, stands within 3 tiles of it (of the nearest of its people, for a camp), and whose last talk with that NPC ended on that line, for a choice of that line's state whose conditions hold for them; then it applies the choice's effects to that player and the NPC says the choice's next lines to them alone, and that offer is spent (the last of those lines is what a later choice may answer). Any other ask changes nothing. An NPC that trades keeps its trade panel after a talk and opens no choices. Solo: the ask is a local call and the one player picks. Co-op: only the player who talked picks; run flags the choice sets reach every peer.

#### Scenario: Solo, a pick
- **GIVEN** one offline player whose talk ended on a line whose state has two choices that hold for them
- **WHEN** they pick the second
- **THEN** its effects apply to them and its next lines play in their talk panel

#### Scenario: Closing picks nothing
- **GIVEN** that panel open
- **WHEN** the player presses pause
- **THEN** the panel closes and no effect applied

#### Scenario: A client's stale ask is refused
- **GIVEN** a host and a client whose player's last talk with the NPC ended on a line with no choices
- **WHEN** the client asks for a choice of an earlier talk's line
- **THEN** the host applies nothing and says nothing

#### Scenario: Out of reach, or a choice the line lacks
- **GIVEN** a player whose talk ended on a line with choices
- **WHEN** they ask from 4 tiles away, or ask for a choice that line does not have
- **THEN** the host applies nothing and the offer stands

#### Scenario: One pick per offer
- **GIVEN** a player who has picked a choice
- **WHEN** they ask for a choice of the same line again without a new talk
- **THEN** the host applies nothing
