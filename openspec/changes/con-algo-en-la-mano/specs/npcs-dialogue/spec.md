## ADDED Requirements

### Requirement: A camp answers at any of its people
The talk point of a standing NPC with mates (a balseros camp) SHALL answer within reach of the one who talks and of each mate who stands in their own place, with the prompt over the nearest of them. Whatever ends the talk, a choice or a trade for being too far away is measured to the nearest of them too, and the player's figure looks at that one. A mate who is out gathering answers nowhere, and neither does the place they left, on the screen of a player who joined meanwhile too. What does not fit in the bag, of a swap or of a favour's pay, is left by that one, and what a favour pays that does fit flies from them. No mate SHALL set out while a living player is within `player_gap_tiles` of their place; another one goes instead. The pile keeps its own point. An NPC who stands alone answers from their own spot. Solo the same.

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

### Requirement: Paying with what you hold out
A trade SHALL be an intent: the player picks a row and the host decides. The host SHALL check that the asker is alive, standing, has met the trader and is within his reach (of the nearest of its people, for a camp), read the held item from its own copy of the inventory, and price the offer as its worth times (1 + markup x wariness), rounded up. The player pays in units of the one held item, rounded up, with no change given. On success the host takes the units, gives the goods (what does not fit lies at the trader's feet, or by the nearest of its people, for a camp) or applies the favour, counts the stock, and answers the asker alone with the trader's own line. An item worth nothing, too few units, and an offer with no stock left SHALL each be refused with their own line and take nothing. A client SHALL never change an inventory itself.

#### Scenario: Solo buys rope from a calm Ramón
- **GIVEN** one offline player holding 3 coconuts (worth 2 each) and Ramón with wariness 0
- **WHEN** they choose the rope (worth 4)
- **THEN** 2 coconuts are gone, 1 rope is theirs, and Ramón answers with his `trade_ok` line

#### Scenario: Not enough
- **GIVEN** the same player holding 1 coconut
- **WHEN** they choose the rope
- **THEN** nothing is taken and Ramón answers with his `trade_short` line

#### Scenario: A client's count is not trusted
- **GIVEN** a host and a client whose player holds 1 coconut
- **WHEN** the client asks for the rope
- **THEN** the host refuses from its own copy of that inventory and the client's inventory is unchanged

### Requirement: One favour
A standing NPC's first quest SHALL be its one favour, kept in the libreta of each player who was asked ("What people asked, in the libreta") and in no other quest log. While it is open, a player who has already met the NPC and for whom every step's conditions hold SHALL see the favour's prompt line ("[E] Darle la madera a Ramón"); their completed hold SHALL make the host apply every step's `on_complete` effects to that player, pay the quest's rewards to that player (an item that does not fit their inventory is laid at the NPC's feet, or by the nearest of its people, for a camp), mark the favour done for the whole party, set the run flag `<quest id>_done`, tell every peer, and play `<quest>_done` to that player. A first talk SHALL never take anything. A player for whom the conditions do not hold gets the `<quest>_active` closing line and nothing is taken or paid. Once done, the favour SHALL never be taken or paid again in that run, by any player. Ramón's favour (`ramon_la_nasa`) SHALL ask for 2 driftwood held by the talking player and pay 1 lobster and 2 rope; his first refusal line SHALL be "Con eso no arreglo ni una jaula de grillos." Solo: one player does the whole favour alone, and the reef's own beach holds the driftwood. Co-op: any one player does it, once, for the party.

#### Scenario: Solo, the favour
- GIVEN a 1-player offline run on island 3 whose player has met Ramón and holds 3 driftwood
- WHEN the player completes the hold
- THEN the prompt had read "[E] Darle la madera a Ramón", the player holds 1 driftwood, 1 lobster and 2 more rope, the favour is done and the flag `ramon_la_nasa_done` is set

#### Scenario: Solo, refused
- GIVEN a 1-player offline run whose player has met Ramón and holds 1 driftwood
- WHEN the player talks
- THEN the closing line is "Con eso no arreglo ni una jaula de grillos." and the inventory is unchanged

#### Scenario: Solo, once
- GIVEN the favour done in a 1-player offline run
- WHEN the player brings 2 more driftwood and talks
- THEN nothing is taken or paid and the closing line comes from `ramon_la_nasa_after`

#### Scenario: Solo, he asks first
- GIVEN a 1-player offline run whose player holds 3 driftwood and has not met Ramón
- WHEN the player talks
- THEN the intro plays and the player still holds 3 driftwood

#### Scenario: Shared in co-op
- GIVEN a host and a client on island 3 (with 1 player the favour is that player's)
- WHEN the client's player does the favour and then the host's player, holding 2 driftwood, meets Ramón and talks again
- THEN the host took the client's wood and paid the client, both peers know the favour is done, the host's player hears `ramon_la_nasa_met_after` and keeps the wood

### Requirement: Later favours
A standing NPC's quests after its first SHALL be favours it takes by hand, each done once a run for the whole party. A player who has already met the NPC and for whom every step's conditions of an open favour hold SHALL see that favour's prompt line (`<quest>_prompt`); when several hold, the first open favour in the NPC's list is the one shown and the one paid. The hold SHALL make the host apply that favour's steps' `on_complete` effects to the player, pay its rewards to the player (an item that does not fit lies at the NPC's feet, or by the nearest of its people, for a camp), mark it done, set the run flag `<quest id>_done`, tell every peer and every player who joins later, and play `<quest>_done` to the player. A first talk SHALL never take anything; but when the player holds, at that first talk, what a later favour asks for, the talk SHALL play that favour's `<quest>_offer` after the greeting in place of the first favour's offer. The first favour keeps the rules of "One favour". Solo: one player does any favour alone. Co-op: any one player does it, once, for the party.

#### Scenario: Solo, the later favour is shown
- **GIVEN** one offline player who has met Ramón, holds Ramón's photo and holds no driftwood
- **WHEN** the prompt is worded
- **THEN** it reads "Darle la foto a Ramón"

#### Scenario: Solo, met with the photo in hand
- **GIVEN** one offline player holding the photo who has not met Ramón
- **WHEN** they talk to him
- **THEN** the greeting is his photo greeting, the closing line comes from `ramon_la_foto_offer`, and the player still holds the photo

#### Scenario: The first open favour comes first
- **GIVEN** a player who has met Ramón and holds 2 driftwood and the photo, with neither favour done
- **WHEN** they complete the hold twice
- **THEN** the first hold pays the trap (`ramon_la_nasa_done`) and the second pays the photo (`ramon_la_foto_done`)

#### Scenario: A client knows
- **GIVEN** a host and a client (with 1 player the host's own record is the whole case)
- **WHEN** the client's player hands Ramón the photo
- **THEN** both peers hold the photo favour done and the flag `ramon_la_foto_done` is set on both
