# npcs-dialogue

## Purpose
NPCs, companions, quests, found texts and the in-game dialogue UI. Content in `docs/CHARACTERS.md`.

## Requirements

### Requirement: NPC resource
Each NPC SHALL be a `.tres` with: id, name, sprite, spawn rules (chains, chance, min island), dialogue mode (`handwritten` | `ai`), profile path (for AI), quests, companion stats (if any), ending flags it sets.

#### Scenario: Minimum island
- GIVEN an NPC whose spawn rules set min island 3
- WHEN island 2 is generated
- THEN that NPC does not spawn

### Requirement: Dialogue UI
Dialogue SHALL show a portrait, the speaker name, text revealed at 40 chars/s with a skip, and 1–3 choices when offered. Voice clips play when available. Co-op: the player who talks drives; others see the text.

#### Scenario: Text reveal
- GIVEN a 120-character line
- WHEN the dialogue opens and the player does not skip
- THEN the full text is revealed after 3 s

### Requirement: Handwritten lines
Minor NPCs and all story beats SHALL read lines from `game/resources/dialogue/*.tres` keyed by NPC id, state and language (es/en).

#### Scenario: English line for a minor NPC
- GIVEN a minor NPC in a given state and the language set to en
- WHEN a player talks to them
- THEN the line comes from `game/resources/dialogue/*.tres` keyed by that NPC's id, that state and en

### Requirement: AI lines
Important NPCs SHALL request lines from `DialogueService` with a context object (island, weather, party, companions alive/dead, quests, run history, recent events). The service returns `{speaker, text, emotion}` or a handwritten fallback within 3 s. The context SHALL never name, describe or count a secret item or the secret cay (secret-cay): a player carrying one, or a run that visited the cay, sends the same context as one that did not. This holds for 1 player as for 4. (Changes docs/GAME_DESIGN.md §16 "AI dialogue and voice" input for secret items and the cay.)

#### Scenario: Offline
- GIVEN no backend reachable
- WHEN Ramón is talked to
- THEN a handwritten fallback line plays within 100 ms and the UI shows no error

#### Scenario: Secrets stay out of the context
- **GIVEN** a 1-player run whose player carries the broken compass and the red-band yarey hat and visited the secret cay
- **WHEN** they talk to Ramón and the client builds the request's context
- **THEN** the context mentions no secret item and no cay, and equals the context built without them

### Requirement: Quests
Quests SHALL be data: steps with conditions (item in inventory, flag set, location reached) and rewards. Quest state is host-authoritative and shared by the party.

#### Scenario: Shared quest step
- GIVEN a quest step whose condition is reaching a location
- WHEN one player reaches that location
- THEN the host marks the step complete and every player in the party sees it complete

### Requirement: Companions
Rescued balseros SHALL follow the nearest player, have their own meters (simplified: thirst, health), a skill effect, a need, and a death that sets ending flags. They board routes with capacity and can be left behind (flag).

#### Scenario: Companion left behind
- GIVEN a rescued companion and a route whose capacity is full without them
- WHEN the route starts
- THEN the companion stays on the island and the left-behind flag is set

### Requirement: Found texts
Found texts SHALL be items that open a reading panel; important ones call `DialogueService` with mode `text`. Reading restores +10 morale once.

#### Scenario: Reading twice
- GIVEN a player with morale 50 and an unread found text
- WHEN they read it twice
- THEN their morale is 60

### Requirement: Ending flags
NPCs, companions, routes and creatures SHALL set flags consumed by `endings-progression` (`ramon_photo`, `caridad_lamp`, `yunior_alive`, `companion_<id>_alive`, `rodriguez_deal`, `others_helped|robbed`, `almendron_a_bordo`, `almendron_hundido`, `galleguito_a_bordo`).

#### Scenario: Caridad's lamp
- GIVEN Caridad's lamp was lit during the run
- WHEN `endings-progression` selects an ending
- THEN it reads the `caridad_lamp` flag as set

#### Scenario: Solo gull flag
- GIVEN a 1-player run on the final crossing
- WHEN the galleguito lands on the player
- THEN `galleguito_a_bordo` is set once and `endings-progression` can read it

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

### Requirement: The companion state contract
An NPC travelling with the party SHALL be a node in the group `party_companions`, inside the run's session, that answers `companion_state()` with a `CompanionState` or its dictionary form: `npc_id`, `health`, `max_health`, `thirst` (0 to 100), `has_meters`, `alive`, `statuses` (the ids of its active `CompanionStatusData`) and `flask` (0 to 1, or none for a companion with no flask; an answer without it has none). The host owns these values and a client holds what it was sent. An answer of the wrong shape (no id, a wrong type, a number that is not finite) SHALL count as no companion; numbers out of range SHALL be clamped. A node outside the session SHALL NOT count for that session's HUD. The starting state of an NPC SHALL come from its companion block (health at its cap, its initial statuses, a full flask if it has one), and an NPC without a companion block has none.

#### Scenario: The dictionary form
- **GIVEN** a node in the group that answers `{npc_id: dayana, health: 20, max_health: 80, thirst: 90}`
- **WHEN** it is read
- **THEN** it is a companion at 25 % health and 90 thirst, alive, with meters and no statuses

#### Scenario: A bad answer
- **GIVEN** a node in the group that answers a dictionary with no `npc_id`
- **WHEN** it is read
- **THEN** it is not a companion

### Requirement: What a companion needs
Each peer SHALL work out a companion's need from its state and the NPC's companion data, taking the first that holds:
- gone (not alive);
- must be carried (an active status with `carried_on_crossings`);
- a cure (an active status with cure items, named by the items' own names);
- water (it has meters and its thirst is at or under the tuning's line);
- hurt (it has meters and its health is at or under the tuning's percentage of its cap);
- a dry flask (it carries a flask and the flask is empty);
- else nothing.

The lines and both thresholds SHALL be data in `companion_badge_tuning.tres`, in Spanish and English.

#### Scenario: Thirst before wounds
- **GIVEN** a companion both thirsty and hurt, with no status
- **WHEN** the need is worked out
- **THEN** it is water

#### Scenario: A status an item cures
- **GIVEN** a companion with an active status cured by aloe
- **WHEN** the need is worked out
- **THEN** it is the cure, and the line names the aloe by its item name

#### Scenario: No meters
- **GIVEN** a companion whose data says it has no meters
- **WHEN** its thirst and health read 0
- **THEN** it needs nothing

### Requirement: The informer
A standing NPC with an informer file SHALL watch the island he stands on. On the host, a living player he can see (not hidden, not submerged) within his reach (the file's day reach, or its shorter night reach from dusk to dawn) is noticed, and so is a player who talks to him. Being noticed starts one grace clock for the party. As the grace runs out he SHALL call his warnings, shown over him on every peer. A party he never notices owes him nothing. His lines are handwritten in Spanish and English and he speaks formally. He cannot be harmed. One offline player can pay him, avoid him or let him inform; no rule needs a teammate.

#### Scenario: Solo goes round him unseen
- **GIVEN** one offline player on Eusebio's island who never comes within 6 tiles of him by day
- **WHEN** 200 s pass
- **THEN** he is idle, has called nothing and no patrol was brought

#### Scenario: Seen, the grace runs
- **GIVEN** one offline player who walks within his reach in plain sight
- **WHEN** 89 s pass
- **THEN** he has called two warnings and has not informed; one second later he has

### Requirement: The daily tribute
A player who has met the informer and holds out an item of value SHALL pay him with the hold: the host takes the number of units of that one item that cover the file's tribute value, rounded up. The prompt offers this only while a tribute is owed and the hand can pay. Once paid he SHALL be silent until the day changes, when a new tribute is owed if he notices the party again. A tribute paid after he informed SHALL stop his signals. In co-op one payment by any player covers the party.

#### Scenario: Solo pays for the day
- **GIVEN** one offline player who has heard his demand and holds 2 coconuts (worth 2 each; the tribute is 3)
- **WHEN** they hold interact on him
- **THEN** both coconuts are gone, he is paid, and 200 more seconds that day bring no warning

#### Scenario: A new day
- **GIVEN** a paid informer
- **WHEN** the day changes and he notices the player again
- **THEN** the grace starts again

#### Scenario: Nothing of worth in hand
- **GIVEN** a player whose hand is empty
- **WHEN** they hold interact on him
- **THEN** he talks, nothing is taken and the tribute is still owed

### Requirement: The boatman's dead motor
A standing NPC with a boatman file SHALL ask for parts. The file lists the item ids he accepts and how many parts fix his motor. When he is stood the host SHALL scatter the file's light parts over his island as pick-ups, each at least the file's distance from him, on cells picked from the run seed, so that the job can be done with nothing from any other island. A player who has met him and carries accepted parts hands them over with the hold; the host takes them from its own copy of that inventory and never more than the motor still needs. A heavy find of an accepted kind lying within his heavy reach SHALL be taken at the same talk and count as the file's worth in parts. When the parts given reach the number needed the motor runs, the run's tow flag is set and his lines change. The favour is the party's and is done once. One offline player does it alone with the light parts; the heavy finds are never required.

#### Scenario: Solo fixes the motor with what lies on his island
- **GIVEN** one offline player on Yoyo's island who has heard his ask and picked up 3 of the 4 scattered parts
- **WHEN** they hold interact on him
- **THEN** the 3 parts are gone, the motor runs and the run flag `lanchero_tow` is set

#### Scenario: Part of the job
- **GIVEN** the same player carrying 1 part
- **WHEN** they hold interact on him
- **THEN** he has 1 of 3, the flag is not set and his prompt is offered again when they carry another

#### Scenario: A heavy find counts for two
- **GIVEN** a wreck battery lying 2 tiles from him and a player carrying 1 spark plug
- **WHEN** they hold interact on him
- **THEN** the battery and the spark plug are gone and the motor runs

#### Scenario: A client hands over parts
- **GIVEN** a host and a client whose player carries 3 parts
- **WHEN** the client's player holds interact on him
- **THEN** the host removes the parts and every peer sees the motor fixed

### Requirement: He leaves at dusk
The boatman SHALL leave his island when dusk starts, or at once if it is already dusk or night, but never sooner than his file's minimum stay after he was stood. When the time left falls to his file's hurry time he calls once, shown over him on every peer. When he leaves, his body is removed on every peer, a notice says so, and he does not return on that island for the rest of the run. If he was given some parts but not enough, something for the trouble (his file's item) is left where he stood. Parts not handed over stay with the players. He leaves on the same clock for one player as for four.

#### Scenario: Solo runs out of time
- **GIVEN** one offline player who gave him 1 part, with 61 s to dusk and his minimum stay over
- **WHEN** 1 s passes, and then 60 more
- **THEN** he calls once to hurry at the first; after the rest he is gone, a rope lies where he stood and the tow flag is not set

#### Scenario: Landing at dusk
- **GIVEN** the party lands on his island at night
- **WHEN** 149 s pass
- **THEN** he is still there; one second later he leaves

### Requirement: Traders
A standing NPC with a trader file SHALL trade. The file lists his offers (an item and count, or a favour applied as effects to the buyer), each offer's worth and stock, how wary he starts, and his reach. When a player's talk with a trader ends, that player's trade panel SHALL open and list the offers with their price in units of the item the player holds out. Ramón (rope, fishing line), Mirta (island 4) and Tito (island 6) are the first three; their lines are handwritten in Spanish and English. One offline player trades alone; no rule needs a teammate.

#### Scenario: Solo, the panel follows the talk
- **GIVEN** one offline player who has done Ramón's favour and holds coconuts
- **WHEN** they talk to him and the talk's last line is dismissed
- **THEN** the trade panel opens with a row for rope, a row for fishing line and a gift row

### Requirement: Paying with what you hold out
A trade SHALL be an intent: the player picks a row and the host decides. The host SHALL check that the asker is alive, standing, has met the trader and is within his reach, read the held item from its own copy of the inventory, and price the offer as its worth times (1 + markup x wariness), rounded up. The player pays in units of the one held item, rounded up, with no change given. On success the host takes the units, gives the goods (what does not fit lies at the trader's feet) or applies the favour, counts the stock, and answers the asker alone with the trader's own line. An item worth nothing, too few units, and an offer with no stock left SHALL each be refused with their own line and take nothing. A client SHALL never change an inventory itself.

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

### Requirement: A gift calms a wary trader
Each trader SHALL start a run with the wariness his file names (0 to 1), shared by the party, and a wary trader's prices are dearer. The panel's gift row hands over one unit of the held item for nothing and lowers his wariness by its worth times his `calm_per_value`. Completing the NPC's own favour SHALL remove the wariness his file says a favour calms. The panel SHALL say when he is wary. NPCs have no group hostility; wariness changes prices only. A lone player calms a trader by the same rule.

#### Scenario: A gift lowers the price
- **GIVEN** one offline player holding chavitos (worth 5) and Ramón at wariness 0.5 (rope costs 5)
- **WHEN** they choose the gift row
- **THEN** one chavito is gone, his wariness is 0 and the rope costs 4

#### Scenario: Stock runs out
- **GIVEN** Ramón has sold his 1 fishing line
- **WHEN** a player chooses it again
- **THEN** nothing is taken and the row reads that it is all gone

### Requirement: The Comité's post
A standing NPC with a post file SHALL keep a neighbourhood watch post on the island it stands on. While the post's lamp is off (dawn and day) the keeper SHALL talk by its own handwritten lines and, having a trader file, trade through the trade panel as any trader. While the lamp is lit (dusk and night) the post SHALL NOT trade: the panel does not open after a talk and the host refuses any ask without taking anything. The keeper's lines are handwritten in Spanish and English: neighbourly Cuban speech by day, formal Spanish as the watch. The post and its light are drawn on every peer and change nothing in the simulation. One offline player can do all of it; no rule needs a teammate.

#### Scenario: Solo trades by day
- **GIVEN** one offline player who has met Fefa, by day, holding a chavito
- **WHEN** they ask for the glass of lemonade
- **THEN** the host takes the chavito and applies the favour, and the watch has noticed nobody

#### Scenario: Closed at night
- **GIVEN** the same player at night, two tiles outside the light
- **WHEN** their peer asks for the same offer
- **THEN** the answer is "not now" and nothing leaves their inventory

### Requirement: The porch light
From dusk to dawn the host SHALL treat a living player who is inside the post's light (within the file's reach of the lamp) and visible (not hidden, not submerged) as seen by the informer's rules: the keeper calls out on every peer, one grace clock runs for the party with its warnings, and at its end the patrol is brought sooner by the same call the informer uses and the keeper signals with a noise the patrol's noise rule hears, every `signal_every_s` seconds until dawn. The run flag `comite_informed` SHALL be set. While the grace runs, if nobody has stood in the light for `forget_s` seconds the keeper SHALL let it go and say so. A talk with the keeper at night counts as being seen. A player who never enters the light, or enters it hidden, is never seen. At dawn the lamp goes out, the alarm and the signals end, and the post trades again. In co-op the grace is the party's; a lone player has the same ways round.

#### Scenario: Solo skirts the light
- **GIVEN** one offline player at night who stays more than 4 tiles from the lamp
- **WHEN** 200 s pass
- **THEN** the keeper has called nothing and no patrol was brought

#### Scenario: Hidden in the light
- **GIVEN** one offline player at night, hidden, 2 tiles from the lamp
- **WHEN** a second passes
- **THEN** nobody was seen

#### Scenario: Seen, and out in time
- **GIVEN** one offline player who steps into the light in plain sight and is called at
- **WHEN** they leave the light and 8 s pass
- **THEN** the keeper lets it go, the light is calm on every peer and nothing was told to the patrol

#### Scenario: Lingering
- **GIVEN** one offline player who stays in the light
- **WHEN** 20 s pass
- **THEN** two warnings were called, the patrol's boats that were away are at the start of their approach, the flag is set, and a noise of 12 tiles is made at the lamp

#### Scenario: Dawn
- **GIVEN** the post has informed
- **WHEN** dawn comes
- **THEN** no further signal is made and the post trades again

### Requirement: The fisheries inspector
A standing NPC with an inspector file SHALL turn up on the share of runs its file gives, decided once from the run seed, on the island and beside the POI its spawn rule names. On a run where he does not turn up nothing of his applies. His lines are handwritten in Spanish and English and he speaks formally. He cannot be harmed and never moves.

#### Scenario: The same run, the same answer
- **GIVEN** a run seed
- **WHEN** the host asks twice whether he turns up
- **THEN** the answer is the same, and over 200 seeds he turns up on about half

#### Scenario: A run without him
- **GIVEN** one offline player on Ramón's reef on a run where he did not turn up, carrying 2 lobster beside Ramón
- **WHEN** 30 s pass
- **THEN** nothing is taken and Ramón says his own lines

### Requirement: Contraband in sight
While the inspector stands on the island, the items his file names are contraband. On the host, a living player he can see (not hidden, not submerged, within his day or night sight) who carries contraband SHALL be stopped, called on every peer. `halt_s` seconds later he SHALL inspect them: all contraband they carry and all loose contraband lying within `seize_tiles` of him or of them (not what still sits in a trap) is removed, and if anything was removed a fine is taken from one other thing they carry: of the stacks that cover `fine_value`, the one of lowest unit value, and of it the units that cover the fine; when no stack covers it, the stack worth most, whole. Things of the file's `fine_last_categories` (tools, what is worn) pay only when nothing else carried has value. A player with nothing of value pays none. A player found with nothing SHALL owe nothing. A stopped player who is farther than `run_tiles` from him before the inspection has run: the host SHALL bring the patrol sooner by the informer's call and the inspector SHALL signal with a noise the patrol's noise rule hears every `signal_every_s` seconds, until he is bribed or the day changes. A player who does not carry contraband, or passes hidden, or leaves it out of his reach, is never stopped. A stop is one player's; one offline player has every option and no rule needs a teammate.

#### Scenario: Solo carries it past him hidden
- **GIVEN** one offline player with 2 lobster, hidden, 2 tiles from him
- **WHEN** a second passes
- **THEN** they are not stopped

#### Scenario: Solo is inspected
- **GIVEN** one offline player with 2 lobster and 6 nails, visible, 2 tiles from him
- **WHEN** 6 s pass without their leaving
- **THEN** they have no lobster and 3 nails, and the run flag `inspector_fined` is set

#### Scenario: The knife is spared
- **GIVEN** a player inspected while carrying lobster, one nail, two chavitos and a knife
- **THEN** the fine is one chavito

#### Scenario: Solo runs
- **GIVEN** the same player stopped
- **WHEN** they are 10 tiles from him before the 6 s end
- **THEN** they keep the lobster, the patrol's boats that were away start their approach, `inspector_called` is set and a noise of 12 tiles is made at his feet every 20 s

#### Scenario: Dropped at his feet, left far off
- **GIVEN** a stopped player who drops the lobster where they stand, another lobster in a trap beside them and a third lying 12 tiles away
- **WHEN** he inspects
- **THEN** only the dropped one is gone

#### Scenario: Found clean
- **GIVEN** a stopped player who ate the lobster before the inspection
- **WHEN** he inspects
- **THEN** nothing is taken and no fine is charged

### Requirement: The bribe
A player who has met the inspector and holds out an item of value that is not contraband SHALL bribe him with the hold: the host takes the units of that one item that cover `bribe_value`, rounded up. The prompt offers this only while he is unbribed and the hand can pay. Bribed, he SHALL stop nobody and make no signal until the day changes. In co-op one bribe by any player covers the party.

#### Scenario: Solo buys the day
- **GIVEN** one offline player who has heard his greeting and holds a chavito (worth 5; the bribe is 4)
- **WHEN** they hold interact on him
- **THEN** the chavito is gone, and standing beside him with 2 lobster for 18 s they are not stopped

#### Scenario: The next day
- **GIVEN** he was bribed
- **WHEN** the day changes and a visible player carries lobster in his sight
- **THEN** they are stopped

### Requirement: Watched lines
While an unbribed inspector stands on the island, the NPC his file names SHALL say, for each of its dialogue states that has a `watched_` counterpart, that counterpart's lines in its place. What the NPC's favour asks, takes and pays SHALL NOT change. With no inspector, or once he is bribed, the NPC says its own lines.

#### Scenario: Ramón offers the favour quietly
- **GIVEN** one offline player meeting Ramón while the inspector stands there
- **WHEN** they talk
- **THEN** they hear Ramón's own greeting and then his watched offer

#### Scenario: The favour is the same favour
- **GIVEN** that player with 2 driftwood
- **WHEN** they talk again
- **THEN** the wood is taken, the lobster and rope are paid, and the lines are the watched ones

#### Scenario: Bribed
- **GIVEN** the inspector was bribed
- **WHEN** they talk to Ramón
- **THEN** Ramón says his own lines

### Requirement: Tito throws a line
Tito's trade data SHALL hold a favour row `cabo` ("Te tiro un cabo"), stock 1 a run, whose one effect lends the buyer, and the buyer alone, a recipe no player starts with (`raft_amarre`, the sailor's lashing: a mend at the raft, usable on his reef) for 2 makes. It is paid for and priced like any favour row, and with exactly 1 player offline the lone player buys it for themselves.

#### Scenario: The row
- **GIVEN** Tito's trade data
- **WHEN** its rows are read
- **THEN** `cabo` is a favour with stock 1 and one TEACH_RECIPE effect with param `lend`, a count of 1 or 2 and a `taught_only` recipe, and its row text fits the trade panel

#### Scenario: Bought, solo
- **GIVEN** 1 player, offline
- **WHEN** the row's effect is applied to them as the trade does
- **THEN** they can open the lashing mend twice

### Requirement: Papo joins by the wreck
Papo SHALL stand beside the launch on an island 3 or later that offers the `wreck_repair` route, at most once a run, on the same spot on every peer. The first talk SHALL play his greeting and joining lines to the player who talked, and he SHALL join the party: his standing figure goes on every peer and his body appears beside the spot on every peer, a joiner included. His lines, spawn rule, meters, skill, flask and ending roles SHALL be data (`resources/npcs/papo.tres`, `dialogue/papo_*.tres`). It works the same for one offline player.

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on island 3, a reef that offers the wreck
- **WHEN** they talk to Papo
- **THEN** they hear his greeting and his offer, and he walks after them

#### Scenario: No wreck, no Papo
- **GIVEN** a reef that does not offer the wreck
- **WHEN** it loads
- **THEN** Papo does not stand there

### Requirement: Companions follow, cross and land
The host SHALL walk a companion after the nearest living player on its island along the island's land grid. It wades the shallows, never enters deep water, stops within 2 tiles and has no collision. When a route starts, a companion within the route's boarding radius SHALL board if the vessel has room after the players: its seats count on a FIXED route, and a swimmers' route takes it only if it can swim. It SHALL land on the next island beside the first living rider of its route, and SHALL be lost if none lives. A route that takes the last living players off its island without it SHALL leave it behind. A client SHALL see its position and state as the host has them and never move it.

#### Scenario: Solo crossing with him
- **GIVEN** one offline player and Papo beside the repaired launch
- **WHEN** the player sails it and lands
- **THEN** Papo boarded with them and stands beside them on the next island

#### Scenario: Vieja has two seats
- **GIVEN** two players and Papo beside the turtle (capacity 2)
- **WHEN** the turtle carries them
- **THEN** Papo stays on the island

### Requirement: Papo's flask
Papo's thirst SHALL drain at the players' base rate ×1.5. At or under thirst 60 he takes a swig from his flask, at 0 thirst he loses health, and at 0 health he dies and lies where he fell. A player holding something his flask takes (rain, still or well water, a coconut, suero, rum) SHALL get a prompt to fill it, and the hold pours one unit in. While the flask holds a drink he keeps players near him company. While it is dry he sinks the Ánimo of every player within 6 tiles by 0.1 a second.

#### Scenario: A dry flask
- **GIVEN** one offline player beside Papo, whose flask is empty
- **WHEN** Ánimo is worked out
- **THEN** it sinks, and his badge says "El pomo vacío"

#### Scenario: A cup of rain
- **GIVEN** one offline player holding a cup of rain beside Papo with a dry flask
- **WHEN** they hold interact on him
- **THEN** the cup is gone and his flask is half full

### Requirement: Papo's skill
A raft built, fitted or mended by a player within 4 tiles of a living Papo SHALL take half its time, on the host and in every peer's progress ring. The wreck's bailing hold SHALL also take half its time while he stands within 4 tiles of the launch.

#### Scenario: A mend beside him
- **GIVEN** one offline player and Papo a tile away
- **WHEN** they mend the raft
- **THEN** it takes half the time it takes without him

### Requirement: The companion lot
Which companions stand in a run SHALL be planned once from the run seed (sha256 of the seed and the NPC id, never the engine's random numbers), the same on every peer and after a restart. A companion takes part through its first ON_GENERATE spawn rule when that rule names no route. Each one SHALL roll its rule's chance and stand on one island of its rule's range. When none rolls, the one whose draw came nearest its chance SHALL stand anyway, and at most 3 SHALL stand. A companion whose rule names a route (Papo) is not in the lot. It works the same for one offline player.

#### Scenario: Every run meets someone
- **GIVEN** any run seed
- **WHEN** the lot is planned
- **THEN** between 1 and 3 companions stand, each on one island of its range

#### Scenario: The same seed, the same plan
- **GIVEN** two plans of the same run seed
- **WHEN** they are compared
- **THEN** they are equal

### Requirement: Dayana on a reef cay
Dayana SHALL stand on the reef cay of islands 3 to 5 that the lot picks for her (chance 0.6), a few tiles from the landing, at most once a run. The first talk SHALL play her greeting and joining lines and she SHALL join the party with her broken ankle. Her lines, spawn rule, status, skill and ending roles SHALL be data (`resources/npcs/dayana.tres`, `dialogue/dayana_*.tres`).

#### Scenario: A lone balsero meets her
- **GIVEN** one offline player on the reef cay the lot picked for her
- **WHEN** they talk to Dayana
- **THEN** they hear her greeting and her deal, and she limps after them

### Requirement: Companion statuses
A companion's active statuses SHALL be synced from the host to every peer. While a status slows it, it SHALL walk at its walk factor times the status's and never run. While a status has it carried on crossings, a swimmers' route SHALL NOT take it. While a status turns its skills off, its skills SHALL NOT work. A player holding one of a status's cure items SHALL get a prompt to cure it, and the hold SHALL take one of each of its cure items from that player and clear the status, or take nothing and say what is missing when one is not carried.

#### Scenario: Aloe alone
- **GIVEN** one offline player holding an aloe and no rag, beside Dayana with her ankle broken
- **WHEN** they hold interact on her
- **THEN** nothing is taken and she says she needs a rag too

#### Scenario: The splint
- **GIVEN** one offline player holding an aloe and carrying a rag, beside Dayana with her ankle broken
- **WHEN** they hold interact on her
- **THEN** both are taken, the ankle is cured on every peer and she walks and runs again

#### Scenario: No swim with a broken ankle
- **GIVEN** Dayana with her ankle broken beside a player who starts a swim
- **WHEN** the route starts
- **THEN** she stays, and with no other player on the island she is left behind

### Requirement: Dayana heals the resting party
A player resting (siesta or night sleep) within 6 tiles of a living Dayana SHALL gain health at her HEAL_PER_NIGHT (30) divided by the full night's length per second of rest, so a full night beside her gives 30. A player resting out of her reach SHALL gain nothing from her. Every peer SHALL read her reach from the synced body.

#### Scenario: A night beside her
- **GIVEN** one offline player asleep by a fire with Dayana a tile away
- **WHEN** ten seconds of the night pass
- **THEN** they have gained a fifteenth of 30 health per ten seconds of a 150-second night

### Requirement: El Chino on the coast cay
El Chino SHALL stand on island 2, the coast cay, when the companion lot picks him (chance 0.6), on the nearest scrub cell a player can walk to from the landing, at most once a run. A spawn rule MAY name terrains to stand on, and then the NPC SHALL stand only on a cell of those terrains. The first talk SHALL play his greeting and joining lines and he SHALL join the party. His lines, spawn rule, skill, fear and ending roles SHALL be data (`resources/npcs/el_chino.tres`, `dialogue/el_chino_*.tres`).

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on the coast cay in a run whose lot picked him
- **WHEN** they talk to the man crouched in the scrub
- **THEN** they hear his greeting and his warning about fire, and he walks after them

### Requirement: El Chino fears a fire at night
A companion that fears fire SHALL be afraid, decided by the host each step, while it is night and a lit fire burns within its fear range (El Chino: 6 tiles). The companion state contract SHALL carry `afraid` (a bool; an answer without it is not afraid; any other type is no companion), synced to every peer. While afraid it SHALL carry its fear aura (El Chino: −0.1 Ánimo a second within 6 tiles, no company) in place of its own, its badge SHALL say the fire must go out, and a talk SHALL play its fear lines. By day, or with no lit fire in range, it SHALL NOT be afraid.

#### Scenario: A fire by night
- **GIVEN** one offline player at night with El Chino a tile away
- **WHEN** a fire burns two tiles off
- **THEN** he is afraid, the player's Ánimo sinks near him and his badge says "Apaguen esa candela"

#### Scenario: A fire by day
- **GIVEN** one offline player by day with El Chino beside a lit fire
- **WHEN** the host steps
- **THEN** he is not afraid

#### Scenario: The client sees the host's fear
- **GIVEN** a host and a client, and a fire lit on the host near El Chino at night
- **WHEN** the host steps
- **THEN** the client's badge shows his fear without the client deciding it

### Requirement: Companions drawn aboard
A companion that boarded a crossing SHALL be drawn on that crossing on every peer, a late joiner included, from the companion record the host sends (where it is and its route's riders). Nothing new is sent. It is drawn in its own composed look:
- seated on an intact shared deck (raft, car, boat, turtle, the mended launch), each in a seat of its own, clear of the riders' spots;
- in the water beside the riders, cut at the water line, on a swimmers' route, a board route or once the deck has broken.

Nothing is drawn for it once the crossing has ended. It works the same for one offline player.

#### Scenario: Solo, Papo on the launch
- **GIVEN** one offline player and Papo beside the mended launch
- **WHEN** the player sails it
- **THEN** Papo is drawn seated on the launch's deck for the whole crossing

#### Scenario: A client sees him aboard
- **GIVEN** a host and a client, both riders of a crossing that Papo boarded
- **WHEN** each peer draws the crossing
- **THEN** both draw Papo seated in the same seat on the deck

#### Scenario: The deck breaks
- **GIVEN** a companion seated on a raft's deck
- **WHEN** the raft breaks at sea
- **THEN** the companion is drawn swimming beside where the deck was

### Requirement: A companion's meters wait at sea
A companion's meters SHALL wait while it is aboard a crossing: its thirst, flask and health are the same when it lands as when it boarded, and nothing at sea hurts it. Solo the same.

#### Scenario: Solo, ten seconds at sea
- **GIVEN** one offline player who sailed the launch with Papo at thirst 70
- **WHEN** ten seconds of the crossing pass
- **THEN** Papo's thirst is still 70
