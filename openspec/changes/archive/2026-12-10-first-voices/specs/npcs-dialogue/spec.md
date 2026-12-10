# Spec Delta

## ADDED Requirements

### Requirement: A standing NPC on the journey
An NPC whose data has presence `STANDING` and a spawn rule with timing `ON_GENERATE` SHALL stand on each island whose index lies in the rule's island range and whose chain is one of the rule's chains, on at most `max_per_run` islands of a run. The host SHALL choose the cell: the free dry cell (beach, dune, scrub or rock) nearest the anchor of the rule's POI on the generated island that a player can walk to from the landing, never the anchor itself; or, when the island has no such POI, the nearest such cell 3 or more cells from the first landing cell. The host SHALL tell every peer, and every player who joins later, where the NPC stands, and each peer SHALL show the NPC there, at the same node path, until the island's furniture goes. An island loaded again (a restart) SHALL show the NPC on the same cell. The NPC SHALL not move, SHALL have no meters and SHALL belong to no group that creatures, patrols or the capture rules read, so it is never a target and cannot be hurt. Its figure SHALL be composed from the tracked people parts with a clothing ramp of its own, not a look slot's. In v1 a matching rule always places (chance and conditions are not rolled). Ramón (`game/resources/npcs/ramon.tres`) SHALL stand on island 3, the first reef of the journey, beside the `lobster_traps` POI, and on no other island.

#### Scenario: Solo, the first reef
- GIVEN a 1-player offline run
- WHEN the player reaches islands 1, 2, 3 and 4 in turn
- THEN Ramón stands on island 3 only, on the cell nearest the lobster traps' anchor that fits, and islands 1, 2 and 4 have no NPC

#### Scenario: Solo, a restart keeps him
- GIVEN a 1-player offline run that left island 3 for island 4
- WHEN the party is sent back to island 3
- THEN Ramón stands on the same cell as before

#### Scenario: Nothing hunts him
- GIVEN a 1-player offline run on island 3
- WHEN creatures, patrols and the capture rules list the players
- THEN each lists the one player and never Ramón

#### Scenario: A client sees him
- GIVEN a host and a client (with 1 player the host's own placement is the whole case)
- WHEN the party reaches island 3
- THEN the client shows Ramón at the host's position under the same node name

#### Scenario: A joiner is told
- GIVEN a host on island 3 whose party has done the favour
- WHEN a player joins
- THEN the joiner shows Ramón at the host's position and knows the favour is done

### Requirement: Talking to a standing NPC
A standing NPC SHALL have a talk point with a held interact of 0.5 s whose prompt reads the NPC's own prompt line with its name ("[E] Hablar con Ramón"). The hold is the host's interaction; when it completes, the host SHALL choose the lines and send them only to the player who talked. That player's HUD SHALL show the talk panel: the capture scene's card with the NPC's figure as the portrait, its name, and the line in the player's language revealed at 40 characters a second. A line stays for the capture scene's hold (1 s plus 1 s per 15 characters of the Spanish text, never less than its reveal plus 2 s) and then gives way to the next; an interact press shows the whole line, and a press on a whole line goes to the next. The panel SHALL close after the last line, on a pause press, when the player is more than 3 tiles from the NPC, goes down, dies or leaves, when a screen or the capture scene takes the HUD, or when the NPC goes. The panel SHALL never pause or block the run; while it is open, and until interact is released after it closes, the player's intent carries no interact press and the interact prompt is hidden. Nobody else sees the panel. Every line SHALL have Spanish and English and wrap to at most 4 lines of the panel in both.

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

### Requirement: Talk order
Per player and per run, a standing NPC's talks SHALL play, from the NPC's `DialogueData`: on the first talk, every line of `greet` in order, then every line of `<quest>_offer` (or of `<quest>_met_after` when the party has already done the favour); on a later talk, one line of `chat` followed by one closing line, from `<quest>_active` while the favour is open and from `<quest>_after` once it is done. A state whose pick is `CYCLE` gives each player its lines in file order, one per talk, and starts again after the last. Ramón's first talk SHALL be 5 to 7 lines that say who he is, that half the traps are his, that he asks about a blue raft with a boy who left three years ago, and that he expects no answer; his `chat` SHALL hold 6 or more lines. He SHALL never name a real person, a brand or a song, never name his son, never say a year in digits, and no line SHALL joke about the missing. Nothing about a talk is kept after the run.

#### Scenario: Solo, first meeting then rotation
- GIVEN a 1-player offline run on island 3
- WHEN the player talks to Ramón nine times without driftwood
- THEN the first talk plays `greet` then `ramon_la_nasa_offer` (7 lines), talks 2 to 8 each play a different `chat` line and a closing line, and talk 9 plays the first `chat` line again

#### Scenario: Solo, a new run
- GIVEN a 1-player offline run in which Ramón was met and helped
- WHEN the player starts a new run and reaches island 3
- THEN he introduces himself again and the favour is open

#### Scenario: Two players rotate apart
- GIVEN two players who have both met Ramón (with 1 player there is one rotation)
- WHEN the first talks twice and then the second talks once
- THEN the second hears the first `chat` line

### Requirement: One favour
A standing NPC's first quest SHALL be its one favour, with no quest log. While it is open, a player who has already met the NPC and for whom every step's conditions hold SHALL see the favour's prompt line ("[E] Darle la madera a Ramón"); their completed hold SHALL make the host apply every step's `on_complete` effects to that player, pay the quest's rewards to that player (an item that does not fit their inventory is laid at the NPC's feet), mark the favour done for the whole party, set the run flag `<quest id>_done`, tell every peer, and play `<quest>_done` to that player. A first talk SHALL never take anything. A player for whom the conditions do not hold gets the `<quest>_active` closing line and nothing is taken or paid. Once done, the favour SHALL never be taken or paid again in that run, by any player. Ramón's favour (`ramon_la_nasa`) SHALL ask for 2 driftwood held by the talking player and pay 1 lobster and 2 rope; his first refusal line SHALL be "Con eso no arreglo ni una jaula de grillos." Solo: one player does the whole favour alone, and the reef's own beach holds the driftwood. Co-op: any one player does it, once, for the party.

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

### Requirement: The NPC in the libreta
When the panel of a player's first talk with a standing NPC closes, that player's libreta SHALL gain one extra line about the NPC, picked from the `met` pool of `game/resources/dialogue/<npc id>_libreta.tres` as (run seed + the player's look slot) modulo the pool's size, under the island's day and mile, shown on the libreta card and kept like an island's line. It SHALL be written once per NPC per run, never for a dead player, and it SHALL not count as the island's own line. Ramón's pool SHALL hold 3 lines, each within the libreta card's limits for an island's line in both languages. The line is local to the peer, as the libreta is.

#### Scenario: Solo, once
- GIVEN a 1-player offline run with run seed 7 on island 3
- WHEN the player talks to Ramón four times
- THEN the libreta gains exactly one line, the pool's line for seed 7 and the player's slot, under island 3's mile, after the first panel closes

#### Scenario: Solo, the next island still writes
- GIVEN that libreta
- WHEN the player reaches island 4
- THEN island 4 writes its own line

#### Scenario: Each player's own
- GIVEN a host and a client on island 3 (with 1 player there is one libreta)
- WHEN only the client's player talks to Ramón
- THEN the client's libreta has the line and the host's does not
