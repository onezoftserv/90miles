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
Dialogue SHALL show a portrait, the speaker name, text revealed at 40 chars/s with a skip, and 1–3 choices when offered. Voice clips play when available. Co-op: only the player who talks sees it ("Talking to a standing NPC").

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
Found texts SHALL be items a player reads from their inventory through the text's READ use, which spends nothing and may be repeated. The host picks pages whose conditions hold for the reader (one by weight, the next unread one, or all in order, as the text says); only the reader's peer opens them, one at a time in its sign-note card. The next unread page SHALL be, among those the reader has not read this run, the first in the text's order that they never read in an earlier run of their profile either, and once every page was read the one read longest ago; each reader's pages are their own, and the pages shown are remembered with the lines people told that player. Reading restores +10 morale once a player and text in a run. A text heard at a fitting rather than read (the radio fragments on El Loco's radio, island-generation "El Loco's radio") SHALL be no item and open no panel: its entries live in the fitting's data and show on the note label, and a player's first hearing of the fitting in a stay restores the same +10 morale once. Its entries are handwritten, Spanish first in the Cuban voice with formal Spanish for official speech, name generic stations only ("la emisora oficial", "una emisora de Miami"), name no real person and quote nobody real. A lone player offline reads and hears them alike. In v3, important ones call `DialogueService` with mode `text`.

#### Scenario: Reading twice
- GIVEN a player with morale 50 and an unread found text
- WHEN they read it twice
- THEN their morale is 60

#### Scenario: Hearing the radio twice
- **GIVEN** one offline player with morale 50 at El Loco's powered radio
- **WHEN** they hear two broadcasts an hour apart
- **THEN** their morale is 60

#### Scenario: The broadcasts read right
- **GIVEN** the radio cave's broadcasts
- **WHEN** they are checked
- **THEN** each has Spanish and English words and a station, every station is "La emisora oficial" or "Una emisora de Miami", and no broadcast names a real station

#### Scenario: Pages in order
- **GIVEN** one offline player carrying a text of five pages read all in order
- **WHEN** they read it and put each page away
- **THEN** the five pages open one after another in the sign-note card and the card closes after the fifth

#### Scenario: Only the reader sees it
- **GIVEN** a host and a client whose player carries a found text
- **WHEN** the client's player reads it
- **THEN** the client is told its pages, the host is not, and the client's player gains the morale on the host

#### Scenario: Solo, the same papers in the next run
- **GIVEN** one offline player who read the first of the bottle's four papers in an earlier run
- **WHEN** they read a bottle in this one
- **THEN** the second paper opens; the third and the fourth in the next two runs, and then the first again

#### Scenario: Two readers of one text
- **GIVEN** a host who never read the diary and a client whose player read its first page in an earlier run
- **WHEN** each reads a copy
- **THEN** the host's player gets the first page and the client's the second

### Requirement: Ending flags
NPCs, companions, routes and creatures SHALL set flags consumed by `endings-progression` (`ramon_photo`, `caridad_lamp`, `companion_<id>_alive`, `captura_trato`, `balseros_ayudados`, `balseros_robados`, `almendron_a_bordo`, `almendron_hundido`, `galleguito_a_bordo`).

#### Scenario: Caridad's lamp
- GIVEN Caridad's lamp was lit during the run
- WHEN `endings-progression` selects an ending
- THEN it reads the `caridad_lamp` flag as set

#### Scenario: Solo gull flag
- GIVEN a 1-player run on the final crossing
- WHEN the galleguito lands on the player
- THEN `galleguito_a_bordo` is set once and `endings-progression` can read it

### Requirement: A standing NPC on the journey
An NPC whose data has presence `STANDING` and a spawn rule with timing `ON_GENERATE` SHALL stand on each island whose index lies in the rule's island range and whose chain is one of the rule's chains, on at most `max_per_run` islands of a run. The host SHALL choose the cell: the free dry cell (beach, dune, scrub, rock, hammock, cliff or steel deck) nearest the anchor of the rule's POI on the generated island that a player can walk to from the landing, never the anchor itself; or, when the island has no such POI, the nearest such cell 3 or more cells from the first landing cell; and from there the NPC steps aside when nobody would see them ("Whoever talks is seen"). The host SHALL tell every peer, and every player who joins later, where the NPC stands, and each peer SHALL show the NPC there, at the same node path, until the island's furniture goes. An island loaded again (a restart) SHALL show the NPC on the same cell. The NPC SHALL not move, SHALL have no meters and SHALL belong to no group that creatures, patrols or the capture rules read, so it is never a target and cannot be hurt. Its figure SHALL be composed from the tracked people parts with a clothing ramp of its own, not a look slot's. A matching rule always places, unless another requirement rolls for it ("The companion lot", "A rolled chance") or leaves the NPC out ("An NPC a chain variant leaves out"). Ramón (`game/resources/npcs/ramon.tres`) SHALL stand on island 3, the first reef of the journey, beside the `lobster_traps` POI; his other places are his cove on the coast cay, the mangrove or the rocky key when that is island 3, and the last island ("Ramón on the last island").

#### Scenario: Solo, the first reef
- GIVEN a 1-player offline run
- WHEN the player reaches islands 1, 2, 3 and 4 in turn
- THEN Ramón stands on island 3, on the cell nearest the lobster traps' anchor that fits and is in plain sight, and on neither island 1 nor island 4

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

### Requirement: Talk order
Per player and per run, a standing NPC's talks SHALL play, from the NPC's `DialogueData`: on the first talk, every line of `greet` in order, then every line of `<quest>_offer` (or of `<quest>_met_after` when the party has already done the favour); on a later talk, one line of `chat` followed by one closing line, from `<quest>_active` while the favour is open and from `<quest>_after` once it is done. News the NPC has for the player takes the place of the `chat` line ("Word gets round"). A state whose pick is `CYCLE` gives each player its lines one per talk, in file order for a player who has heard none of them in an earlier run ("Nobody starts over"), and starts again after the last. Ramón's first talk SHALL be 5 to 7 lines that say who he is, that half the traps are his, that he asks about a blue raft with a boy who left three years ago, and that he expects no answer; his `chat` SHALL hold 6 or more lines. He SHALL never name a real person, a brand or a song, never name his son before he holds the photo ("La foto"), and never say a year in digits; he may laugh at himself and at the sea while he asks, never at the boy ("Reírse de to'"). Of a talk, a run leaves only who was met ("NPC memory") and which lines were heard; favours, trust and answers start anew.

#### Scenario: Solo, first meeting then rotation
- **GIVEN** a 1-player offline run on island 3, the profile's first
- **WHEN** the player talks to Ramón nine times without driftwood
- **THEN** the first talk plays `greet` then `ramon_la_nasa_offer` (7 lines), talks 2 to 8 each play a different `chat` line and a closing line, and talk 9 plays the first `chat` line again

#### Scenario: Solo, a new run
- **GIVEN** a 1-player offline run in which Ramón was met and helped
- **WHEN** the player starts a new run and reaches island 3
- **THEN** he greets them as a face he knows and the favour is open again

#### Scenario: Two players rotate apart
- **GIVEN** two players who have both met Ramón in this run for the first time (with 1 player there is one rotation)
- **WHEN** the first talks twice and then the second talks once
- **THEN** the second hears the first `chat` line

### Requirement: One favour
A standing NPC's first quest SHALL be its one favour, kept in the libreta of each player who was asked ("What people asked, in the libreta") and in no other quest log. While it is open, a player who has already met the NPC and for whom every step's conditions hold SHALL see the favour's prompt line ("[E] Darle la madera a Ramón"); their completed hold SHALL make the host apply every step's `on_complete` effects to that player, pay the quest's rewards to that player (an item that does not fit their inventory is laid at the NPC's feet, or by the nearest of its people, for a camp), mark the favour done for the whole party, set the run flag `<quest id>_done`, tell every peer, and play `<quest>_done` to that player. A first talk SHALL never take anything. A player for whom the conditions do not hold gets the `<quest>_active` closing line and nothing is taken or paid. Once done, the favour SHALL never be taken or paid again in that run, by any player. Ramón's favour (`ramon_la_nasa`) SHALL ask for 2 driftwood held by the talking player and pay 1 lobster and 2 rope; his first refusal line SHALL be "Sin los dos palos no arreglo ni una jaula de grillos." Solo: one player does the whole favour alone, and the reef's own beach holds the driftwood. Co-op: any one player does it, once, for the party.

#### Scenario: Solo, the favour
- GIVEN a 1-player offline run on island 3 whose player has met Ramón and holds 3 driftwood
- WHEN the player completes the hold
- THEN the prompt had read "[E] Darle la madera a Ramón", the player holds 1 driftwood, 1 lobster and 2 more rope, the favour is done and the flag `ramon_la_nasa_done` is set

#### Scenario: Solo, refused
- GIVEN a 1-player offline run whose player has met Ramón and holds 1 driftwood
- WHEN the player talks
- THEN the closing line is "Sin los dos palos no arreglo ni una jaula de grillos." and the inventory is unchanged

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
When the panel of a player's first talk with a standing NPC closes, that player's libreta SHALL gain one extra line about the NPC, picked from `game/resources/dialogue/<npc id>_libreta.tres`: from the `known` pool when this player met the NPC in an earlier run, however it ended ("NPC memory"), or from `known_<state>` when the file has one for the state the talk opened in, else from the pool of that state (`met_<state>`) when the file has one ("The note says what the talk told"), else from the `met` pool. The line SHALL be the pool's at (run seed + the player's look slot) modulo its size, or the first after it that this player has not read, or, when all were read, the one read longest ago. It is written under the island's day and mile, shown on the libreta card and kept like an island's line. It SHALL be written once per NPC per run (a note of a `met_<state>` or `known_<state>` pool is one of its own, so whoever has such a pool may have one line of each), never for a dead player, and it SHALL not count as the island's own line. Every NPC the libreta writes about SHALL have 3 `known` lines, each within the libreta card's limits for an island's line in both languages, which name nobody as a stranger and never say how an earlier run ended. The line is local to the peer, as the libreta is.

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

#### Scenario: Solo, somebody met in the run before
- GIVEN a 1-player offline profile whose last run talked to Ramón and ended
- WHEN the next run talks to him for the first time
- THEN the libreta gains a line of his `known` pool, and the run after that another one

#### Scenario: Solo, an old friend by his boat
- **GIVEN** a 1-player offline profile that knows Ramón from an earlier run
- **WHEN** the next run's first talk with him is by his boat
- **THEN** the libreta gains the line of the `known` pool of that state, about him and the boat

### Requirement: The companion state contract
An NPC travelling with the party SHALL be a node in the group `party_companions`, inside the run's session, that answers `companion_state()` with a `CompanionState` or its dictionary form: `npc_id`, `health`, `max_health`, `thirst` (0 to 100), `hunger` (0 to 100; an answer without it reads full), `has_meters`, `alive`, `statuses` (the ids of its active `CompanionStatusData`) and `flask` (0 to 1, or none for a companion with no flask; an answer without it has none). The host owns these values and a client holds what it was sent. An answer of the wrong shape (no id, a wrong type, a number that is not finite) SHALL count as no companion; numbers out of range SHALL be clamped. A node outside the session SHALL NOT count for that session's HUD. The starting state of an NPC SHALL come from its companion block (health at its cap, hunger at its `start_hunger`, its initial statuses, a full flask if it has one), and an NPC without a companion block has none.

#### Scenario: The dictionary form
- **GIVEN** a node in the group that answers `{npc_id: dayana, health: 20, max_health: 80, thirst: 90}`
- **WHEN** it is read
- **THEN** it is a companion at 25 % health, 90 thirst and full hunger, alive, with meters and no statuses

#### Scenario: A bad answer
- **GIVEN** a node in the group that answers a dictionary with no `npc_id`
- **WHEN** it is read
- **THEN** it is not a companion

#### Scenario: The hunger key
- **GIVEN** a node in the group that answers `{npc_id: papo, hunger: 140}`
- **WHEN** it is read
- **THEN** its hunger reads 100

### Requirement: What a companion needs
Each peer SHALL work out a companion's need from its state and the NPC's companion data, taking the first that holds:
- gone (not alive);
- fled into the water from a squad;
- asks to stay (an active status that keeps it on the island);
- cannot swim (an active status with `carried_on_crossings` and nothing that cures it): it needs a seat on a crossing, and the line says that, never that it cannot walk;
- a cure (an active status with cure items, named by the items' own names);
- a night's rest (an active status only a night's rest cures);
- water (it has meters and its thirst is at or under the tuning's line);
- food (it has meters and its hunger is at or under the tuning's hunger line);
- hurt (it has meters and its health is at or under the tuning's percentage of its cap);
- out of its daily pills;
- frightened by a fire at night;
- a dry flask (it carries a flask and the flask is empty);
- else nothing.

The lines and the thresholds SHALL be data in `companion_badge_tuning.tres`, in Spanish and English.

#### Scenario: Thirst before wounds
- **GIVEN** a companion both thirsty and hurt, with no status
- **WHEN** the need is worked out
- **THEN** it is water

#### Scenario: Hunger between thirst and wounds
- **GIVEN** a companion hungry and hurt, with full thirst and no status
- **WHEN** the need is worked out
- **THEN** it is food, and the line reads "Tiene hambre"

#### Scenario: A status an item cures
- **GIVEN** a companion with an active status cured by aloe
- **WHEN** the need is worked out
- **THEN** it is the cure, and the line names the aloe by its item name

#### Scenario: No meters
- **GIVEN** a companion whose data says it has no meters
- **WHEN** its thirst, hunger and health read 0
- **THEN** it needs nothing

#### Scenario: An ankle that aloe mends
- **GIVEN** one offline player with Dayana, whose broken ankle halves her walk and keeps her out of the water
- **WHEN** the need is worked out
- **THEN** it is the cure, and the line names the aloe and the rag; not "can't walk", which hid what mends her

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
The boatman SHALL leave his island when dusk starts, or at once if it is already dusk or night, but never sooner than his file's minimum stay after he was stood, nor sooner than his file's talk stay (90 s) after a player met him for the first time: whoever has just heard what he needs has time to look for it, and is called to hurry even if he had already called. When the time left falls to his file's hurry time he calls once, shown over him on every peer. When he leaves, his body is removed on every peer, a notice says so in words that hold at any hour, to the players on the island and to nobody at sea, and he does not return on that island for the rest of the run. If he was given some parts but not enough, something for the trouble (his file's item) is left where he stood. Parts not handed over stay with the players. He leaves on the same clock for one player as for four.

#### Scenario: Solo runs out of time
- **GIVEN** one offline player who gave him 1 part, with 61 s to dusk and his minimum stay over
- **WHEN** 1 s passes, and then 60 more
- **THEN** he calls once to hurry at the first; after the rest he is gone, a rope lies where he stood and the tow flag is not set

#### Scenario: Solo, met as he was about to leave
- **GIVEN** one offline player who talks to him for the first time 4 s before he would leave, at night
- **WHEN** 30 s pass, and then 60 more
- **THEN** he calls to hurry at the first, and at the last he is gone

#### Scenario: Landing at dusk
- **GIVEN** the party lands on his island at night
- **WHEN** 149 s pass
- **THEN** he is still there; one second later he leaves

### Requirement: Traders
A standing NPC with a trader file SHALL trade. The file lists his offers (an item and count, or a favour applied as effects to the buyer), each offer's worth and stock, how wary he starts, and his reach. When a player's talk with a trader ends, that player's trade panel SHALL open and list the offers with their price in units of the item the player holds out, and show at its right, in slots like the strip's, that item with the highlighted offer's price and under it what the offer gives. Ramón (rope, fishing line), Mirta (island 4) and Tito (island 5, the last reef, since island 6 became the final bar) are the first three; their lines are handwritten in Spanish and English. One offline player trades alone; no rule needs a teammate.

#### Scenario: Solo, the panel follows the talk
- **GIVEN** one offline player who has done Ramón's favour and holds coconuts
- **WHEN** they talk to him and the talk's last line is dismissed
- **THEN** the trade panel opens with a row for rope, a row for fishing line and a gift row

#### Scenario: The last reef's trader
- **GIVEN** the shipped journey and NPCs
- **WHEN** Tito's and Fefa's spawn rules are read
- **THEN** both stand on island 5 only, on the reef, and no NPC's rule names island 6 with the reef's chain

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
From dusk to dawn the host SHALL treat a living player who is inside the post's light (within the file's reach of the lamp) and visible (not hidden, not submerged) as seen by the informer's rules: the keeper calls out on every peer, one grace clock runs for the party with its warnings, and at its end the patrol is brought sooner by the same call the informer uses and the keeper signals with a noise the patrol's noise rule hears, every `signal_every_s` seconds until dawn. The run flag `comite_informed` SHALL be set. While the grace runs, if nobody has stood in the light for `forget_s` seconds the keeper SHALL let it go and say so. The edge of the light SHALL be drawn as one ring while it is calm and as two, one inside the other, while its keeper is alarmed. A talk with the keeper at night counts as being seen. A player who never enters the light, or enters it hidden, is never seen. At dawn the lamp goes out, the alarm and the signals end, and the post trades again. In co-op the grace is the party's; a lone player has the same ways round.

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
- **THEN** the keeper lets it go, the light is calm, with one ring, on every peer and nothing was told to the patrol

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
Papo SHALL stand beside the launch on an island 3 or later that offers the `wreck_repair` route, at most once a run, on the same spot on every peer. The first talk SHALL play his greeting and joining lines to the player who talked, which end with the question of taking him along ("Taking a companion along"), and on a yes he SHALL join the party: his standing figure goes on every peer and his body appears beside the spot on every peer, a joiner included. His lines, spawn rule, meters, skill, flask and ending roles SHALL be data (`resources/npcs/papo.tres`, `dialogue/papo_*.tres`). It works the same for one offline player.

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on island 3, a reef that offers the wreck
- **WHEN** they talk to Papo
- **THEN** they hear his greeting and his offer, and on "Vente conmigo" he walks after them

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
A companion MAY carry a flask (Papo and Ramón 100 units, Yunior 40, the others 60), full when it joins. Papo's thirst SHALL drain at the players' base rate ×1.5, Marisol's at ×1.5 too, Tomás's at ×1.3, the others' at the base rate. At or under thirst 60 a companion takes a 20-unit swig from its flask, at 0 thirst it loses health, and at 0 health it dies and lies where it fell. A player holding something its flask takes (every fresh water: rain, still or well water, boiled water and the water pouch, these two for as much as a cup of rain; a coconut, suero; rum only for Papo and Ramón) SHALL get a prompt to fill it, and the hold pours one unit in, never past the flask's size. A flask MAY carry a full and a dry aura: while Papo's flask holds a drink he keeps players near him company, and while it is dry he sinks the Ánimo of every player within 6 tiles by 0.1 a second. A flask with no aura of its own SHALL leave the companion's own aura on (Dayana's and El Chino's company), and a fear aura SHALL still come first. A dry flask SHALL make the badge say "El pomo vacío" unless a need that comes before it holds ("What a companion needs").

#### Scenario: A dry flask
- **GIVEN** one offline player beside Papo, whose flask is empty
- **WHEN** Ánimo is worked out
- **THEN** it sinks, and his badge says "El pomo vacío"

#### Scenario: A cup of rain
- **GIVEN** one offline player holding a cup of rain beside Papo with a dry flask
- **WHEN** they hold interact on him
- **THEN** the cup is gone and his flask is half full

#### Scenario: Dayana drinks the cup she is handed
- **GIVEN** one offline player holding a cup of rain beside Dayana, whose flask is dry and whose thirst is 30
- **WHEN** they hold interact on her
- **THEN** the prompt read "Darle agua a Dayana", the cup is gone, she drinks from the flask until her thirst is over 60, and she still keeps the player company

#### Scenario: A full flask outlasts the old clock
- **GIVEN** Dayana or El Chino with a full flask and no water handed over
- **WHEN** 1,250 seconds pass
- **THEN** they are alive, where a dry flask would have killed them

#### Scenario: A full flask takes no more
- **GIVEN** one offline player holding a coconut beside Dayana, whose flask is full
- **WHEN** they hold interact on her
- **THEN** the prompt does not offer water, the coconut stays in hand and she says her flask is full

#### Scenario: Solo, boiled water
- **GIVEN** one offline player holding a cup of boiled water, or a water pouch, beside El Chino with a dry flask
- **WHEN** they hold interact on him
- **THEN** the prompt read "Darle agua a El Chino", it is gone and his flask has 50 units

### Requirement: Papo's skill
A raft built, fitted or mended by a player within 4 tiles of a living Papo SHALL take half its time, on the host and in every peer's progress ring. The wreck's bailing hold SHALL also take half its time while he stands within 4 tiles of the launch.

#### Scenario: A mend beside him
- **GIVEN** one offline player and Papo a tile away
- **WHEN** they mend the raft
- **THEN** it takes half the time it takes without him

### Requirement: The companion lot
Which companions stand in a run SHALL be planned once from the run seed (sha256 of the seed and the NPC id, never the engine's random numbers), the same on every peer and after a restart. A companion takes part through its first ON_GENERATE spawn rule when that rule names no route. Each one SHALL roll its rule's chance and stand on one island of its rule's range. When none rolls, the one whose draw came nearest its chance SHALL stand anyway, and at most 3 SHALL stand. The plan does not read the journey: a companion whose rule names a chain stands only when the party's island at that stop is of that chain, so a party that steers elsewhere may not meet it. A companion whose rule names a route (Papo) is not in the lot. A companion whose rule has its own roll (`own_roll`: Yunior) is not in the lot either and does not count toward its 3: it SHALL roll its own chance from the run seed with the lot's draws and stand on one island of its range, or on none. It works the same for one offline player.

#### Scenario: Every run meets someone
- **GIVEN** any run seed
- **WHEN** the lot is planned
- **THEN** it holds between 1 and 3 companions, each on one island of its range

#### Scenario: The same seed, the same plan
- **GIVEN** two plans of the same run seed
- **WHEN** they are compared
- **THEN** they are equal

#### Scenario: Yunior rolls apart
- **GIVEN** any run seed
- **WHEN** the lot is planned
- **THEN** Yunior is not in it, and his own roll stands him on one island of 2 to 5 or on none, the same for the same seed

### Requirement: Dayana on a reef cay
Dayana SHALL stand on the reef cay of islands 3 to 5 that the lot picks for her (chance 0.35), a few tiles from the landing, at most once a run. The first talk SHALL play her greeting and joining lines which end with the question of taking her along ("Taking a companion along"), and on a yes she SHALL join the party with her broken ankle. As she says her deal, one aloe SHALL be laid on dry ground within 10 tiles of her, since a reef has none of its own, and one rag within the same reach when neither the reef nor the party has one. Her lines, spawn rule, status, skill and ending roles SHALL be data (`resources/npcs/dayana.tres`, `dialogue/dayana_*.tres`).

#### Scenario: A lone balsero meets her
- **GIVEN** one offline player on the reef cay the lot picked for her
- **WHEN** they talk to Dayana
- **THEN** they hear her greeting and her deal, and on "Vente conmigo" she limps after them

#### Scenario: The aloe she asks for
- **GIVEN** one offline player on the reef cay the lot picked for her
- **WHEN** she asks for an aloe and a rag
- **THEN** one aloe lies a short walk from where she stood

#### Scenario: The rag she asks for
- **GIVEN** one offline player with no rag on a reef cay with none, where the lot picked her
- **WHEN** she asks for an aloe and a rag
- **THEN** one rag lies a short walk from her, and on a reef that has one already none is added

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
A player resting (siesta or night sleep) within 6 tiles of a living Dayana SHALL gain health at her HEAL_PER_NIGHT (30) divided by the full night's length per second of rest, so a full night beside her gives 30, on top of what the rest itself gives back and at no cost in food (survival-meters "Food turns into health"). A player resting out of her reach SHALL gain nothing from her. Every peer SHALL read her reach from the synced body.

#### Scenario: A night beside her
- **GIVEN** one offline player asleep by a fire with Dayana a tile away
- **WHEN** ten seconds of the night pass
- **THEN** they have gained a fifteenth of 30 health from her, besides the rest's own

### Requirement: El Chino on the coast cay
El Chino SHALL stand on island 2, the coast cay, when the companion lot picks him (chance 0.35), on the nearest scrub cell a player can walk to from the landing, at most once a run. A spawn rule MAY name terrains to stand on, and then the NPC SHALL stand only on a cell of those terrains. The first talk SHALL play his greeting and joining lines which end with the question of taking him along ("Taking a companion along"), and on a yes he SHALL join the party. His lines, spawn rule, skill, fear and ending roles SHALL be data (`resources/npcs/el_chino.tres`, `dialogue/el_chino_*.tres`).

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on the coast cay in a run whose lot picked him
- **WHEN** they talk to the man crouched in the scrub
- **THEN** they hear his greeting and his warning about fire, and on "Vente conmigo" he walks after them

### Requirement: El Chino fears a fire at night
A companion that fears fire SHALL be afraid, decided by the host each step, while it is night and a lit fire burns within its fear range (El Chino: 6 tiles). The companion state contract SHALL carry `afraid` (a bool; an answer without it is not afraid; any other type is no companion), synced to every peer. While afraid it SHALL carry its fear aura (El Chino: −0.1 Ánimo a second within 6 tiles, no company) in place of its own, its badge SHALL say the fire must go out, and a talk SHALL play its fear lines. By day, or with no lit fire in range, it SHALL NOT be afraid.

#### Scenario: A fire by night
- **GIVEN** one offline player at night with El Chino a tile away
- **WHEN** a fire burns two tiles off
- **THEN** he is afraid, the player's Ánimo sinks near him and his badge says "Apaga esa candela"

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
- sitting on an intact shared deck (raft, car, boat, turtle, the mended launch), each in a seat of its own, clear of the riders' spots;
- in the water beside the riders, cut at the water line, on a swimmers' route, a board route or once the deck has broken, when it swims there from its seat, and there it goes on stroking to keep up, each out of step with the next.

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
- **THEN** the companion goes into the water from its seat and is drawn swimming to its place beside where the deck was

### Requirement: A companion's meters wait at sea
A companion's meters SHALL wait while it is aboard a crossing: its thirst, flask and health are the same when it lands as when it boarded, and nothing at sea hurts it. Solo the same.

#### Scenario: Solo, ten seconds at sea
- **GIVEN** one offline player who sailed the launch with Papo at thirst 70
- **WHEN** ten seconds of the crossing pass
- **THEN** Papo's thirst is still 70

### Requirement: A companion's hunger
The host SHALL drain the hunger of a companion with meters, while it stands on an island with the party, at the players' base hunger rate times its block's share of a ration (`consumption_mult`: Marisol ×1.25, Tomás ×0.75, Yunior ×0.5, the others ×1); aboard a crossing it waits, as its thirst does. It starts at its block's `start_hunger` (100, Yunior 15). Solo: the same with one offline player.

#### Scenario: Half an hour with no food
- **GIVEN** one offline player and Papo at full hunger on an island
- **WHEN** 2,000 s pass and nobody feeds him
- **THEN** his hunger is 0 and he starts to lose health

#### Scenario: Marisol eats for two
- **GIVEN** Marisol and Papo at full hunger
- **WHEN** 400 s pass on the island
- **THEN** Marisol's hunger is 75 and Papo's 80

### Requirement: Starving costs health
At 0 hunger a companion SHALL lose its block's `starved_health_per_s` (0.1) each second and heal nothing; with hunger and thirst above 0 it heals as before, and at 0 health it dies as before. Solo: the same.

#### Scenario: Starving heals nothing
- **GIVEN** a companion at 0 hunger and full thirst, at 50 health
- **WHEN** 10 s pass
- **THEN** its health is 49

### Requirement: Feeding a companion
A player holding food at a living companion's talk point SHALL get the prompt "Darle de comer a <name>" ("Feed <name>"), unless a cure or its pill is in hand; what its flask takes (a coconut) is drink, never food. Food from a can is handed over by a player who carries what opens it (crafting-inventory "What opens a can"); without it there is no such prompt, the row over the companion says what is missing and nobody turns the can down. The hold SHALL, on the host, take one unit from the held slot and raise the companion's hunger by the hunger it gives a player, capped at 100; the companion says a `fed` line, or its `fed_poco` line when the food leaves its hunger no more than `hunger_rearm` (15) over the line where it is hungry, and nothing else of the food applies to it. What the food leaves (the empty can, the conch's shell) is the player's. Solo: a lone player feeds from their own bag.

#### Scenario: A cooked fish for Papo
- **GIVEN** one offline player holding a cooked fish beside Papo at hunger 20
- **WHEN** they hold interact on him
- **THEN** the fish is gone, his hunger is 55 and he says a fed line

#### Scenario: The prompt
- **GIVEN** a player holding a cooked fish beside El Chino
- **WHEN** the prompt shows
- **THEN** it reads "Darle de comer a El Chino"

#### Scenario: A coconut is drink
- **GIVEN** Papo at hunger 20 with a full flask
- **WHEN** one offline player holds a coconut out to him
- **THEN** the coconut stays in the bag, his hunger stays 20 and he says his flask is full

#### Scenario: Solo, a can for El Chino
- **GIVEN** one offline player holding a can of meat beside El Chino at hunger 20
- **WHEN** they carry no opener and look, and then carry a knife and hold interact on him
- **THEN** first the prompt is the talk's, with "Te falta con qué abrir la lata."; then the can is gone, his hunger is 50, he says a fed line, the knife wore by one use and the empty can is the player's

#### Scenario: Solo, only a bite
- **GIVEN** one offline player who feeds Papo at hunger 10 something that leaves him at 45
- **WHEN** he answers
- **THEN** he asks for the main course, and does not give thanks for a meal

### Requirement: What a companion will not eat
A companion SHALL take nothing and say a line when it is fed: at or over its block's `fed_full_at` (90) hunger, a `food_full` line; food that is spoiled (podrido), an unknown plant the party has not named, or food whose use can poison or hurt (an `APPLY_STATUS` effect, or a `METER_ADD` that lowers health: raw fish, raw crab; never what comes out of a can), a `food_refused` line. A refusal SHALL be true of what was held out: a `food_refused` line speaks of raw, rotten or unknown food only, never of food that is just turning, which they eat; and good food of the sea turned down for the red tide gets the `food_red_tide` line each of them has. Solo: the same.

#### Scenario: Full
- **GIVEN** Dayana at hunger 95
- **WHEN** one offline player holds a cooked fish out to her
- **THEN** the fish stays in the bag and she says she is full

#### Scenario: Raw fish
- **GIVEN** Papo at hunger 10
- **WHEN** a player holds a raw fish out to him
- **THEN** the fish stays in the bag and he turns it down

#### Scenario: An unknown plant
- **GIVEN** a hungry companion and a player holding a noni the party has not named
- **WHEN** they hold it out
- **THEN** it stays in the bag and the companion turns it down

#### Scenario: Solo, the red tide
- **GIVEN** one offline player on an island with the red tide, holding a fresh roasted fish out to El Chino
- **WHEN** he turns it down
- **THEN** he speaks of the red tide, and says nothing of raw or rotten

### Requirement: A hungry companion says so
At hunger at or under the badge tuning's `hunger_need_at` (30), a companion's need SHALL be food ("Tiene hambre"), and the host SHALL have it call out one of its `hungry` lines over its head, on every peer, as its hunger falls through that line, and not again until its hunger has been over that line by more than `hunger_rearm` (15); a talk while it is hungry plays its `hungry` lines ("A need told once"). Each of the ten companions SHALL have its own `hungry` (7 lines or more), `fed` (5), `food_full` (2) and `food_refused` (2) lines in Spanish and English, which take turns; a companion with a flask SHALL have 3 or more `flask_filled` lines and 2 or more `flask_empty`. A `fed` or `flask_filled` line SHALL NOT say that the belly or the flask is full, and each `food_refused` line SHALL let the player guess all three reasons: raw, spoiled or unknown. Solo: the same.

#### Scenario: The call
- **GIVEN** one offline player and Tomás at hunger 30.5
- **WHEN** his hunger falls under 30
- **THEN** he calls out a hungry line over his head once, and his badge reads "Tiene hambre"

#### Scenario: Every companion has its lines
- **GIVEN** the ten companions' talk files
- **WHEN** their states are read
- **THEN** each has that many hungry, fed, food_full and food_refused lines in both languages

#### Scenario: Four meals in a run
- **GIVEN** one offline player who feeds Papo four times
- **WHEN** he thanks them each time
- **THEN** he says four different lines

#### Scenario: Solo, a bite and hungry again
- **GIVEN** one offline player and Papo, who called out that he is hungry and was given food that left him at hunger 40
- **WHEN** his hunger falls under 30 once more
- **THEN** he calls nothing out, and his badge reads "Tiene hambre"

### Requirement: Yunior hides on a cay
Yunior (`resources/npcs/yunior.tres`, age 12) SHALL stand alone on the island of 2 to 5 that his own roll picks (chance 0.4), on a scrub or dune cell a player can walk to from the landing, at most once a run. His rule names the cays that have such ground (the coast cay, the reef cay, the lighthouse cay, the storm cay and the shipwreck reef); where the run deals another one at his island he stands nowhere in that run. His lines, rule, needs, fear and ending roles SHALL be data (`resources/npcs/yunior.tres`, `dialogue/yunior_*.tres`), and his NPC SHALL name *El Niño* as its arrival ending.

#### Scenario: Found hiding
- **GIVEN** one offline player on the island Yunior's roll picked, one of the cays that his rule names
- **WHEN** the island loads
- **THEN** Yunior stands on a scrub or dune cell of it, and on no other island of the run

#### Scenario: No ground for him
- **GIVEN** a solo run, offline, that deals the rocky key at the island Yunior's roll picked
- **WHEN** that island and those after it load
- **THEN** he stands on none of them, and "Lo visto" sends nobody to look for him there

### Requirement: Yunior joins when fed
A talk with Yunior's standing figure SHALL play his greeting on a player's first talk and then: with nothing to eat in hand, his ask for food, and he stays; with food he will not eat in hand (raw or poisonous, rotten, an unknown plant), his refusal, and he stays, the food kept. While a player holds food at his figure, the prompt SHALL read "Darle de comer a Yunior" ("Feed Yunior"). With food he eats in hand, the host SHALL take one from the held slot and he SHALL join the party with his hunger raised by the food's gain, saying his joining line. Solo: a lone player feeds him from their own bag.

#### Scenario: Hungry, he asks
- **GIVEN** one offline player with nothing in hand beside Yunior
- **WHEN** they talk to him
- **THEN** he greets them, asks for food and does not join

#### Scenario: A cooked fish
- **GIVEN** one offline player holding a cooked fish beside Yunior, who starts at hunger 15
- **WHEN** they hold interact on him
- **THEN** the fish is gone, he joins at hunger 50 and says his joining line

#### Scenario: A raw fish
- **GIVEN** one offline player holding a raw fish beside Yunior
- **WHEN** they hold interact on him
- **THEN** the fish stays in the bag, he says he will not eat it and does not join

### Requirement: Yunior follows his first feeder
A companion whose follow mode is FIRST_FEEDER SHALL walk after the player who fed it first while that player is alive and on the island, and after the nearest player otherwise. A feeder who has launched is off the island from the launch, not from the landing. When its feeder is dead or off the island, the next player to feed it SHALL become its feeder. Solo: the lone player is his feeder.

#### Scenario: Two players
- **GIVEN** a host and a client, and the client's player fed Yunior first
- **WHEN** the host's player stands nearer him than the client's
- **THEN** he walks after the client's player

#### Scenario: The feeder sails first
- **GIVEN** Yunior ashore, the player who fed him at sea on a crossing and a teammate still on the island
- **WHEN** the teammate walks away from him
- **THEN** he walks after the teammate

#### Scenario: The party's run is gone on with
- **GIVEN** a co-op run in which Papo fed Yunior first, left for later by its host
- **WHEN** the host goes on with it and Papo comes back
- **THEN** Yunior walks after Papo, not the host

### Requirement: Yunior's needs
Yunior SHALL eat half rations (hunger at the players' rate ×0.5) and start at hunger 15, with 60 health and a flask of 40. He SHALL take no seat on any vessel, so he rides any vessel the riders fit on, a full turtle included. A swimmers' route longer than 12 tiles SHALL leave him behind, and he says so as it leaves. Left behind, every living player SHALL lose 20 morale.

#### Scenario: He fits anywhere
- **GIVEN** the turtle (two seats) with two players riding it
- **WHEN** the boarding rule is asked about Yunior
- **THEN** he may ride, and a companion who takes a seat may not

#### Scenario: Too far to swim
- **GIVEN** the binoculars-and-swim route, longer than 12 tiles of swimming
- **WHEN** the boarding rule is asked about Yunior
- **THEN** he may not ride it and refuses it

### Requirement: Sharks scare Yunior
A companion with panic creatures SHALL, on the host, when a living creature of its list comes within its panic range while it stands ashore, cost every living player its panic morale and call out its `shark_panic` line, once per creature per landing. Yunior: reef sharks and El Tigre within 6 tiles, −10 morale. Solo: the lone player loses the morale.

#### Scenario: A reef shark in the shallows
- **GIVEN** one offline player with Yunior on a reef cay
- **WHEN** a reef shark comes within 6 tiles of him, and stays
- **THEN** the player's morale falls by 10 once and he shouts

### Requirement: Yunior in the endings
When Yunior arrives, *El Niño* SHALL be the ending (los-finales' order). Lost, his phone SHALL lie on the empty chair in *Los que llegamos*, and *Solo* SHALL show the last trace he left (its `last_wall` slot: the scene's own `loss` slot reads only the scene's lines).

#### Scenario: He made it
- **GIVEN** a run whose fates say Yunior arrived
- **WHEN** the ending is picked
- **THEN** it is *El Niño*

#### Scenario: Lost on the way
- **GIVEN** a run whose fates say Yunior died and another companion arrived
- **WHEN** *Los que llegamos* is read
- **THEN** its empty chair holds his phone, set in the sun to charge

### Requirement: A joined companion's favours
A companion travelling with the party SHALL take its NPC's favours through the hold on its talk point, as a standing NPC does: while an open favour's step conditions hold for the player, the prompt reads `<quest>_prompt`; the completed hold makes the host apply its effects and rewards to that player, mark it done for the party, set `<quest id>_done`, tell every peer and play `<quest>_done`. Food, drink, a cure or a dose in hand come first. Solo: one player pays alone.

#### Scenario: Solo, a favour at the talk point
- **GIVEN** one offline player with Yunior in the party, carrying the solar charger and holding nothing he eats or drinks
- **WHEN** they look at his talk point and complete the hold
- **THEN** the prompt read "Darle el cargador a Yunior", the charger is gone from their inventory, the favour is done, the flag `yunior_el_telefono_done` is set and he says his `yunior_el_telefono_done` lines

#### Scenario: Food in hand comes first
- **GIVEN** the same player carrying the charger and holding cooked fish, with Yunior hungry
- **WHEN** they complete the hold
- **THEN** he eats the fish, the charger is still theirs and the favour is still open

#### Scenario: Done once
- **GIVEN** the favour done in a 1-player offline run
- **WHEN** the player carries a second charger (a restarted island laid it again) and talks to him
- **THEN** the prompt is his plain talk, nothing is taken and he chats

#### Scenario: A client pays through the host
- **GIVEN** a host and a client whose player carries the charger, with Yunior in the party (with 1 player the favour is that player's)
- **WHEN** the client's player completes the hold
- **THEN** the host took the charger from its own copy of that inventory, both peers know the favour is done, the client heard the done lines and neither peer's prompt offers the favour again

### Requirement: Yunior's charger
Yunior's first favour, *El teléfono* (`yunior_el_telefono`), SHALL ask for the solar charger (`cargador_solar`) carried anywhere in the talking player's inventory, take it, and pay nothing else. His done lines say the battery now moves and only the signal is missing; afterwards his chat says the phone charges. Solo: one player finds the charger and hands it over alone.

#### Scenario: Solo hands over the charger
- **GIVEN** one offline player with Yunior in the party and the charger in a slot they are not holding
- **WHEN** they complete the hold on his talk point
- **THEN** the charger is taken, nothing is given, and his next chat lines come from his after-charger chat

#### Scenario: Without it he chats
- **GIVEN** one offline player with Yunior in the party and no charger
- **WHEN** they complete the hold holding nothing
- **THEN** the prompt read "Hablar con Yunior", nothing is taken and he chats, his phone "charging" in the sun

### Requirement: Telling Yunior about his uncle
Yunior's second favour, *Tío* (`yunior_tio`), SHALL be the truth: it holds while the talking player holds his uncle's watch (`reloj_del_tio`) in hand, its prompt reads "Darle el reloj del tío a Yunior", and the completed hold takes the watch, costs that player 15 morale and sets `yunior_tio_done`. Afterwards his chat speaks of the watch. Told once, it is never offered again. Solo: the one player tells him and bears the cost.

#### Scenario: Solo tells him
- **GIVEN** one offline player with Yunior in the party, morale 60, holding the watch in hand
- **WHEN** they complete the hold on his talk point
- **THEN** the prompt read "Darle el reloj del tío a Yunior", the watch is gone, their morale is 45, `yunior_tio_done` is set and he says his `yunior_tio_done` lines

#### Scenario: Only the teller pays
- **GIVEN** a host and a client, Yunior in the party, the client's player holding the watch (with 1 player the teller is that player)
- **WHEN** the client's player tells him
- **THEN** the client's player loses 15 morale and the host's player loses none

### Requirement: Lying to Yunior about his uncle
Yunior's third favour (`yunior_tio_callado`) SHALL be the lie: it holds while the talking player carries the watch but does not hold it in hand, and he has not been told; its prompt reads "Decirle a Yunior que no lo has visto", and the completed hold takes nothing and sets `yunior_tio_callado_done`. Afterwards his chat waits for his uncle. The truth can still be told later; once told, the lie is never offered. Solo: the one player chooses alone.

#### Scenario: Solo lies and keeps the watch
- **GIVEN** one offline player with Yunior in the party, the watch in their inventory and driftwood in hand
- **WHEN** they complete the hold on his talk point
- **THEN** the prompt read "Decirle a Yunior que no lo has visto", the watch is still theirs, `yunior_tio_callado_done` is set, their morale is unchanged and his next chat lines come from his after-lie chat

#### Scenario: The truth after the lie
- **GIVEN** that lie told
- **WHEN** the player holds the watch in hand at his talk point and completes the hold
- **THEN** he is told: the watch is taken, the player loses 15 morale and `yunior_tio_done` is set

#### Scenario: No lie after the truth
- **GIVEN** a 1-player offline run where Yunior was told, and a second watch (a restarted island laid it again) in the player's inventory, not in hand
- **WHEN** they look at his talk point
- **THEN** the prompt is his plain talk and the hold sets no flag

### Requirement: A companion's call on the last island
A companion whose data names a last-island call SHALL call out that line to every peer once a run, on the journey's last island, while its flag (if it names one) is set: as it lands or joins there, or as the favour setting the flag is done there. Never on another island, never twice, never once it is dead or left behind. Yunior's call (`phone_call`, his missed call home) waits for `yunior_el_telefono_done`. Solo: the one player hears it.

#### Scenario: Solo lands on the last island
- **GIVEN** a 1-player offline run, Yunior in the party with the charger handed over
- **WHEN** they land on the journey's last island
- **THEN** he calls out his `phone_call` line once, and landing there again after a restart does not repeat it

#### Scenario: The charger handed over on the last island
- **GIVEN** a 1-player offline run on the last island with Yunior and the charger carried
- **WHEN** the player hands it over
- **THEN** he says his done lines and calls out `phone_call` once

#### Scenario: Not before
- **GIVEN** a 1-player offline run with the charger handed over on island 3
- **WHEN** the party lands on islands 4 and 5 of a 6-island journey
- **THEN** he does not call

#### Scenario: A client hears the call
- **GIVEN** a host and a client landing on the last island with Yunior and his charger handed over (with 1 player the host hears it)
- **WHEN** he calls
- **THEN** both peers show his `phone_call` line over him

### Requirement: Yunior's errands in the endings
Yunior's ending roles SHALL read his errands from the run's flags. *El Niño* (arrived): with the charger, his phone finds signal and a message from his mother; told, his uncle's watch is on his wrist; lied to and never told, he leaves word with the shore for a man in a blue cap, that he went ahead. *Devuelto*, alive with the charger: his mother's call reaches the cutter's deck. *Los que llegamos*, lost: the empty chair's phone has the charger plugged in, in place of the plain line. Solo: the same with one player.

#### Scenario: El Niño, both errands
- **GIVEN** a 1-player run ending in El Niño with `yunior_el_telefono_done` and `yunior_tio_done` set
- **WHEN** the ending's pages are built
- **THEN** the beach holds his phone line and then his watch line, and not his blue-cap line

#### Scenario: El Niño, the lie
- **GIVEN** El Niño with only `yunior_tio_callado_done` set
- **WHEN** the pages are built
- **THEN** the beach holds his blue-cap line and neither his phone nor his watch line

#### Scenario: Devuelto with the phone
- **GIVEN** a run ending Devuelto with `companion_yunior_alive` and `yunior_el_telefono_done` set
- **WHEN** the pages are built
- **THEN** the deck holds his call line; without the charger, or with Yunior dead, it does not

#### Scenario: The empty chair, charged
- **GIVEN** Los que llegamos with Yunior lost and `yunior_el_telefono_done` set
- **WHEN** the pages are built
- **THEN** the empty chair holds the charged-phone line and not the plain one; without the flag it holds the plain one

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

### Requirement: Joining by a favour
A favour's reward `JOIN_PARTY` SHALL make the NPC it names (its own NPC when it names none) join the party from where it stands once the talk's lines are said: its standing figure goes on every peer and its companion body appears beside the spot, as for a companion that joins by talking. An NPC whose own favour pays its joining SHALL never join on a talk, and SHALL stand by its own spawn rules: it takes no part in the companion lot and does not count toward the lot's three companions a run. The NPC needs a companion block; without one the reward does nothing. Solo: one player's hand-over is enough.

#### Scenario: Solo, he joins
- **GIVEN** one offline player on the last island who has met Ramón and holds the photo
- **WHEN** they hand it over
- **THEN** Ramón's standing figure is gone, his companion body stands beside his spot and follows the player, and the flag `companion_ramon_alive` is set

#### Scenario: A talk does not take him
- **GIVEN** one offline player on the first reef who meets Ramón with no photo
- **WHEN** they talk to him twice
- **THEN** he is still standing and has not joined

#### Scenario: Outside the lot
- **GIVEN** any run seed
- **WHEN** the companion lot is planned and the NPC keeper counts the companions that stood
- **THEN** Ramón is in neither

### Requirement: Ramón on the last island
A spawn rule SHALL be able to name the journey's last island (`last_island`); it holds only there, within its own island range. Ramón SHALL stand on the journey's last island from island 3 on, on any chain or handmade island, on the free dry cell 3 or more cells from the landing, besides his first reef and his cove; he stands on at most three islands of a run. Solo and co-op are the same.

#### Scenario: Solo, he waits at the end
- **GIVEN** one offline player on a journey of four islands
- **WHEN** they reach island 4
- **THEN** Ramón stands there, three or more cells from the landing

#### Scenario: Not on a short journey's coast cay
- **GIVEN** a journey of two islands whose last is the coast cay
- **WHEN** the party reaches it with no cove boat offered
- **THEN** Ramón does not stand there

### Requirement: La foto
Ramón's second favour, `ramon_la_foto` ("La foto"), SHALL ask for his son's photo (`foto_del_hijo`) held by the talking player, take it, and pay the player 1 bidón, set the flag `ramon_photo`, open the *Nudo del pescador* keepsake (`UNLOCK_KEEPSAKE`) and make Ramón join the party. The hand-over SHALL play `ramon_la_foto_done`, whose first line is "Rolandito. Mira cómo se ríe, el muy sinvergüenza. Nunca se quiso retratar serio." Joined, he SHALL be a companion with his own flask, one seat and no skill, and his talks SHALL play his companion lines (the `chat` entries for `companion_ramon_alive`). The photo SHALL stay with a rider who falls into the sea. Solo: one player finds the photo, hands it over and crosses with him.

#### Scenario: Solo, the photo
- **GIVEN** one offline player on the last island holding the photo, who has met Ramón
- **WHEN** they complete the hold
- **THEN** the photo is gone, they hold a bidón, `ramon_photo` and `keepsake_nudo_pescador` are set, the first line was "Rolandito. Mira cómo se ríe, el muy sinvergüenza. Nunca se quiso retratar serio." and Ramón joins

#### Scenario: Solo, his companion talk
- **GIVEN** Ramón joined in a 1-player offline run
- **WHEN** the player talks to him
- **THEN** the line comes from his companion chat, never his reef chat

### Requirement: Favours asked in turn
A favour after an NPC's first that has `<quest>_active` lines SHALL be asked in turn: the favour asked in turn is the first open favour after the first, in the NPC's list order, that has `<quest>_active` lines, and only once the first favour is done. A favour that one of the NPC's spawn rules lays for SHALL be asked in turn only on an island where the rule standing the NPC lays for it; elsewhere it is neither offered nor reminded of, and a player who carries what it asks still pays it. The talk that pays a favour SHALL play its `<quest>_done` lines and then, when a favour is now asked in turn that this player has not heard, that favour's `<quest>_offer`. A later talk of a player who has not heard the offer of the favour asked in turn SHALL play that offer in place of a chat line and closing line. Once a player has heard it, their talks SHALL play a chat line and then one line of its `<quest>_active` while it is open. Once no favour is asked in turn and the first favour is done, the closing line SHALL come from the `<quest>_after` of the last done favour in list order that has `_after` lines and that no rule lays for on another island only, else from the first favour's: those lines may point at what stands where the favour was done. A favour with no `_active` lines SHALL never be asked in turn and keeps the rules of "Later favours". Each player hears an offer once; whether anyone in the party heard it is kept for the run on the host. Solo: one player hears every offer and pays every favour alone. Co-op: any player may pay it, once, for the party, and each player hears the offer themselves.

#### Scenario: Solo, the traps are asked after the wood
- **GIVEN** one offline player who has met Ramón and holds 2 driftwood
- **WHEN** they hand him the wood
- **THEN** the talk plays `ramon_la_nasa_done` and then `ramon_las_nasas_offer`

#### Scenario: Solo, then the traps are open
- **GIVEN** that player after that talk, holding no traps
- **WHEN** they talk to him again
- **THEN** the talk is one `chat` line and one `ramon_las_nasas_active` line

#### Scenario: A teammate who was not there
- **GIVEN** a party in which one player paid *La nasa* and another player has met Ramón but not heard the traps
- **WHEN** the other player talks to him
- **THEN** their talk is `ramon_las_nasas_offer`, and their next talk ends with a `ramon_las_nasas_active` line

#### Scenario: Before the wood, nothing is asked
- **GIVEN** a player who has met Ramón with *La nasa* open
- **WHEN** they talk to him again
- **THEN** the talk is one `chat` line and one `ramon_la_nasa_active` line, as before

#### Scenario: A favour taken by hand is never asked
- **GIVEN** a player after *La nasa* and *Las nasas* are done, with *La foto* open
- **WHEN** they talk to Ramón on the first reef
- **THEN** no line of `ramon_la_foto_offer` plays and the closing line comes from `ramon_las_nasas_after`

#### Scenario: Solo, no traps on the last cay
- **GIVEN** one offline player who meets Ramón on the last cay
- **WHEN** they mend his trap and talk to him again
- **THEN** he thanks them, asks for no traps, and the later talk closes with a `ramon_la_nasa_after` line

#### Scenario: Asked on the reef, met again on the last cay
- **GIVEN** a player who heard *Las nasas* on the first reef and did not pull them
- **WHEN** they talk to Ramón on the last cay
- **THEN** he does not remind them, and four traps they carry would still pay the favour

#### Scenario: The traps done, met again on the last cay
- **GIVEN** one offline player who pulled the four traps on the first reef
- **WHEN** they talk to Ramón on the last cay
- **THEN** the talk closes with a `ramon_la_nasa_after` line, and none about a boat that waits by those traps

### Requirement: What a favour lays
A spawn rule MAY name one favour of its NPC (`lays_for`) and the things laid for it (`lays`: spawn entries). It MAY name `join` in place of a favour: the things are then laid as the NPC says the lines it joins the party with. The host SHALL lay them the first time that favour is asked on an island where that rule stands the NPC, and again each time that island loads anew while the favour is open and was asked, never twice on one load. ITEM rows SHALL be laid as pick-ups that every peer and every player who joins later see, with the harvest hold of their set; their cells are cells of their terrain within their reach of the NPC's place (the cell nearest it, whether or not they stepped aside from there: "Whoever talks is seen") that a player walks to from it, beside one of their listed terrains when they list any, apart from each other, never on another NPC's cell or under an interactable; when fewer cells fit than a row needs, the cells are drawn again without the listed side terrain, then without the spacing. CREATURE rows SHALL be laid as the island's creatures, one beside each item laid before them in laying order, on a cell of their terrain at exactly their reach from that item, else nearer, never on the item. A row whose chance is under 1 is laid only when its draw comes up. The draw is seeded by the run seed, the island number, the NPC and the favour, so the same run lays the same cells. An ITEM row MAY be laid `only_short`: its count is then what the favour takes, and the host SHALL lay only what is missing after what every living player on the island carries and what lies on its ground, and nothing when a player there can already pay the favour; those cells also keep off the raft's ground and the other places kept clear for the interact button. A favour that nobody has been asked lays nothing, and an island where nobody talks to the NPC keeps its loot and creatures. Solo: one player's ask lays everything.

#### Scenario: Nothing before the ask
- **GIVEN** one offline player on the first reef who has not paid *La nasa*
- **WHEN** they meet Ramón
- **THEN** no `nasa_de_ramon` lies on the island and the island has only its own morays

#### Scenario: Solo, the ask lays the traps and the morays
- **GIVEN** one offline player on the first reef
- **WHEN** Ramón asks them for his traps
- **THEN** four `nasa_de_ramon` pick-ups lie on shallows within 14 tiles of him, each at least 4 tiles from the others when the island allows it, each taking a 4 s hold, and two more morays lie each 2 tiles from one of the first two traps

#### Scenario: The same run lays the same cells
- **GIVEN** the same run seed, island and NPC
- **WHEN** the lay cells are drawn twice
- **THEN** both draws give the same cells

#### Scenario: A restart lays them again
- **GIVEN** a party that was asked for the traps on the first reef and has not paid them
- **WHEN** the first reef loads anew
- **THEN** the traps and the two morays are laid again

#### Scenario: A client sees the traps
- **GIVEN** a host and a client on the first reef (with 1 player the host's own pick-ups are the whole case)
- **WHEN** the client's player is asked for the traps
- **THEN** the client sees the four traps and can pull one, which goes to the client's player

#### Scenario: Solo, only what is short
- **GIVEN** one offline player with one nail in the bag, on an island with two nails on the ground, and a favour that takes four laid `only_short`
- **WHEN** the favour is asked
- **THEN** one more nail is laid

#### Scenario: The whole party's bags count
- **GIVEN** a host and a client with one nail each on an island with none (with 1 player the host's own bag is the whole case)
- **WHEN** the client's player is asked for four nails
- **THEN** two nails are laid, at the same spots on both peers, and none when the host's player is asked after

### Requirement: Las nasas
On the first reef, once *La nasa* is paid, Ramón SHALL ask for *Las nasas* (`ramon_las_nasas`): his four `nasa_de_ramon` traps, laid at the reef's edge with a moray beside two of them. A player holding the four sees "Darle las nasas a Ramón"; the hand-over SHALL take the four traps from that player and pay rope ×3 and La Esperanza II for the next crossing (`GRANT_ROUTE esperanza_nasas`, carried by Ramón), and play his `ramon_las_nasas_done` lines. `nasa_de_ramon` SHALL weigh 2.5, stack four to a slot, never be island loot, and have no use and no trade value. Solo: one player pulls the four traps and rides with up to two companions.

#### Scenario: Solo, the hand-over
- **GIVEN** one offline player on the first reef who has heard *Las nasas* and holds four `nasa_de_ramon`
- **WHEN** they complete the hold on Ramón
- **THEN** they hold no trap and three more rope, the flag `ramon_las_nasas_done` is set, and La Esperanza II is moored by Ramón

#### Scenario: Three traps are not enough
- **GIVEN** a player who has heard *Las nasas* and holds three traps
- **WHEN** they talk to Ramón
- **THEN** the talk closes with a `ramon_las_nasas_active` line and they keep the three

### Requirement: Caridad at the keeper's house
Caridad (`npcs/caridad.tres`) SHALL stand at the keeper's house (POI `keepers_house`) of the lighthouse key (chain `lighthouse_caridad`) every time the party lands there, at most once a run, on whichever island of the journey the key is. She is an important NPC with handwritten lines (`dialogue/caridad_talk.tres`): she greets, chats one line a talk after the first, offers *El queroseno* at the first meeting, and greets as a colleague a player who is a *Maestro* and whom she has never met. Her look is her own: an old woman in the naval academy's faded navy, grey-white hair in a bun. Her voice is formal and precise, never swears (so her lines need no clean variant), says "¡Mira que tú eres bruto!" with love, corrects how people speak, and quotes José Martí with his own words only, never invented ones. The first meeting writes one line about her in the player's libreta, picked from the run seed and the player's slot. Solo: one player meets her, hears every line and gets the libreta line.

#### Scenario: Solo, she is home
- **GIVEN** one offline player on a journey whose second island is the lighthouse key
- **WHEN** the party lands on that island
- **THEN** Caridad stands within 2 tiles of the keeper's house's cell, and talking to her plays her greeting and then `caridad_el_queroseno_offer`

#### Scenario: Not on another island
- **GIVEN** a journey with no lighthouse key
- **WHEN** the party lands on each of its islands
- **THEN** Caridad stands on none of them

#### Scenario: A colleague
- **GIVEN** one offline player whose background is *Maestro* and who has never met her in any run
- **WHEN** they meet her
- **THEN** her greeting is the Maestro's own greeting

### Requirement: Alfredo at the keeper's house
Doctor Alfredo SHALL also stand at the keeper's house of the lighthouse key when the party lands there before he has stood anywhere else that run (his own once-a-run limit), so a party can take him along before the letter; where the companion lot places him is unchanged. He joins on a talk as he does elsewhere. Solo: one player meets him there and he joins them.

#### Scenario: Solo, both at the house
- **GIVEN** one offline player on a journey whose second island is the lighthouse key, Alfredo not met before
- **WHEN** the party lands on that island
- **THEN** Alfredo stands within 3 tiles of the keeper's house's cell beside Caridad, and a talk with him has him join

### Requirement: El queroseno
Caridad's first favour, *El queroseno* (`caridad_el_queroseno`), SHALL ask for two drums of kerosene (`bidon` ×2). When it is first asked on the key, the host SHALL lay two `bidon` pick-ups for it on shallows beside deep water within 18 tiles of her, at least 5 tiles apart when the island allows (the rules of "What a favour lays"). A player holding two drums sees "Darle los bidones a Caridad"; the hand-over SHALL take the two drums from that player (any two: one they carried before counts) and set the run flag `caridad_lamp`, and she plays her `caridad_el_queroseno_done` lines, which tell the party to look back at the light on the last crossing. When a player whose background is *Maestro* is standing in the session at the hand-over, she SHALL also give her medal: the keepsake *Medalla de la Caridad* opens in every player's profile when the run ends (the la-foto keepsake flag), and her done lines include the medal. The drums SHALL keep every other use: a party may keep them for the almendrón or the wreck's motor instead. Solo: one player fetches the two drums and hands them over; a solo *Maestro* earns the medal alone.

#### Scenario: Solo, the ask lays two drums
- **GIVEN** one offline player who has just met Caridad
- **WHEN** her offer plays
- **THEN** two `bidon` pick-ups lie on shallows within 18 tiles of her

#### Scenario: Solo, the lamp is lit
- **GIVEN** that player holding 2 drums
- **WHEN** they hand them to her
- **THEN** both drums are gone, the run flag `caridad_lamp` is set, her done lines play, and the keepsake flag of the medal is not set

#### Scenario: A Maestro in the party
- **GIVEN** a player holding 2 drums and another player, standing, whose background is *Maestro*
- **WHEN** the first player hands the drums over
- **THEN** `caridad_lamp` and the medal's keepsake flag are both set

#### Scenario: A downed Maestro does not count
- **GIVEN** the only *Maestro* of the party is downed
- **WHEN** another player hands the drums over
- **THEN** `caridad_lamp` is set and the medal's keepsake flag is not

### Requirement: A reward with conditions
A reward of a standing NPC's favour that names conditions SHALL be paid only when its conditions hold at the hand-over, tested against the player who hands it over (a condition scoped to any player tests every standing player of the session); a reward whose conditions fail is skipped and the rest of the favour is paid as usual. A reward with no conditions is always paid. Solo: the conditions are tested against the one player.

#### Scenario: Skipped, the rest paid
- **GIVEN** a favour whose rewards are a flag and a keepsake gated on a *Maestro*, and a party with no *Maestro*
- **WHEN** a player pays it
- **THEN** the flag is set, the keepsake flag is not, and the favour is done

### Requirement: La carta
Once *El queroseno* is paid, Caridad SHALL ask in turn for *La carta* (`caridad_la_carta`): to carry a letter to her brother Octavio in Hialeah. The favour asks for nothing and can never be asked before the lamp is lit. A player who has heard the offer sees "Llevar la carta de Caridad"; taking it SHALL give that player the letter `carta_de_caridad` and set the run flag `caridad_carta`, and she plays her `caridad_la_carta_done` lines. The letter SHALL weigh 0.05, never be island loot, be kept overboard, have no use and no trade value, and read as a sealed envelope in her hand. Her brother died in 2003; she does not know. Solo: one player takes the letter.

#### Scenario: Solo, asked right after the lamp
- **GIVEN** one offline player who hands Caridad the two drums
- **WHEN** that talk plays
- **THEN** it plays `caridad_el_queroseno_done` and then `caridad_la_carta_offer`

#### Scenario: Solo, the letter is taken
- **GIVEN** that player after that talk
- **WHEN** they talk to her again
- **THEN** they hold `carta_de_caridad`, `caridad_carta` is set and her `caridad_la_carta_done` lines play

#### Scenario: Never before the lamp
- **GIVEN** a player meeting Caridad for the first time with the lamp unlit
- **WHEN** the talk plays
- **THEN** no line of `caridad_la_carta_offer` plays

### Requirement: Telling Caridad
While Doctor Alfredo is with the party, the talk that gives the letter SHALL add Alfredo's whisper (he knew Octavio in Hialeah and buried him in 2003) and end with a choice: tell her (`caridad_verdad`) or keep quiet (`caridad_callado`). Telling SHALL set the run flag `caridad_verdad` and play her `caridad_la_carta_told` lines; keeping quiet SHALL set `caridad_callado` and play `caridad_la_carta_kept`. Either way the letter stays with the party. A player who closes the choice without picking SHALL be asked again at their next talk with her while Alfredo is with the party and neither flag is set; once one is set the choice is never offered again that run. Without Alfredo nobody in the game knows, and no choice is offered. Solo: the one player picks; Alfredo is a companion, so a solo player with him along gets the same choice.

#### Scenario: Solo, with Alfredo along
- **GIVEN** one offline player with Alfredo in the party who takes the letter
- **WHEN** the talk runs to its last line
- **THEN** one line was Alfredo's, under his name, and a choice of two opens

#### Scenario: Telling her
- **GIVEN** that choice open
- **WHEN** the player picks telling her
- **THEN** `caridad_verdad` is set, her `caridad_la_carta_told` lines play and the player still holds the letter

#### Scenario: Asked again
- **GIVEN** a player who closed that choice without picking
- **WHEN** they talk to her again with Alfredo still along
- **THEN** the talk ends with the same choice

#### Scenario: No Alfredo, no choice
- **GIVEN** a party without Alfredo
- **WHEN** a player takes the letter
- **THEN** no choice opens and neither flag is set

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

### Requirement: Another voice in a talk
A line of a standing NPC's talk whose speaker is another NPC SHALL show under that NPC's name and with that NPC's portrait; every other line (the NPC's own, the narrator's, the player's) shows under the talk's NPC as before. Solo: the same.

#### Scenario: Alfredo's whisper
- **GIVEN** a talk with Caridad holding a line whose speaker is Alfredo
- **WHEN** that line shows
- **THEN** the panel names Alfredo and shows his portrait, and the next line of hers names Caridad again

### Requirement: A companion with the party
The condition "NPC in party" SHALL hold when the companion it names has joined the party this run, is alive, and stands with the party on the island the tested player is on; it fails before the companion joins and once it died, was left behind or stayed. A negated one holds in exactly the other cases. Solo: the companion is with the one player.

#### Scenario: Alfredo along
- **GIVEN** one offline player whom Alfredo has joined, on an island with him
- **WHEN** "NPC in party: alfredo" is tested for them
- **THEN** it holds, and it fails for "NPC in party: papo"

#### Scenario: Left behind
- **GIVEN** Alfredo was left behind on the island before
- **WHEN** the condition is tested on the next island
- **THEN** it fails

### Requirement: Caridad asks at night
After a player's first meeting with Caridad, a talk of theirs with her at night (20:00 to 06:00) under a clear sky SHALL end with her asking them to point at Polaris, and when that talk runs to its last line the sky panel SHALL open on that player's screen at her house. A clear sky is a clear weather with the norte not yet greyed (the norte's cloud level). She asks only when that player may count a find now (fewer than three, two in-game hours since their last, not held after a wrong pick), and never when the talk's last line opens a choice or the talk asks or pays one of her favours: the letter's choice, the kerosene's thanks and the letter's ask come first and she asks at the next talk. Her first ask (`caridad_leccion_ask_1`, `caridad_leccion_ask_2`) tells how: Polaris is not the brightest star but the one that does not move; the two stars at the lip of the Dipper point to it at five times their gap; with the Dipper under the sea, Cassiopeia's W. A later ask is one line (`caridad_leccion_again_1`). Otherwise her talk ends with one line of hers: by day, to a player with no find yet, that she will test them at night (once a player, `caridad_leccion_tonight_1`); at night under clouds, that there is no lesson under this sky (`caridad_leccion_cloudy_1`); at night too soon or while held, to let the sky turn (`caridad_leccion_wait_1`). A player with three finds hears none of these. Her lesson lines are hers: a teacher's standard Spanish, no digits, at most four rows. Solo: one player is asked, points, and hears every line alone.

#### Scenario: Solo, asked at night
- **GIVEN** one offline player who has met Caridad on the lighthouse key, at 22:00 under a clear sky, with no finds
- **WHEN** they talk to her again and the talk runs to its end
- **THEN** her talk ends with `caridad_leccion_ask_1` and `caridad_leccion_ask_2`, and the sky panel is open on their screen

#### Scenario: Come back at night
- **GIVEN** one offline player who has met Caridad, at 10:00, with no finds
- **WHEN** they talk to her, and then talk to her again
- **THEN** the first talk ends with `caridad_leccion_tonight_1`, the second does not, and no sky panel opens

#### Scenario: Under the norte's clouds
- **GIVEN** one offline player who has met Caridad, at 22:00, with the island's norte at its cloud level
- **WHEN** they talk to her
- **THEN** her talk ends with `caridad_leccion_cloudy_1` and no sky panel opens

#### Scenario: The letter's choice comes first
- **GIVEN** a player at night under a clear sky whose talk with Caridad ends on the letter's question with Alfredo along
- **WHEN** the talk runs to its end
- **THEN** none of her lesson lines plays and the choice panel opens, not the sky panel

#### Scenario: A favour's talk is the favour's
- **GIVEN** one offline player who has met Caridad, at 22:00 under a clear sky, carrying both drums
- **WHEN** they talk to her, and then talk to her again
- **THEN** the first talk holds her thanks and the letter's ask and no lesson line, and the second ends with her ask

#### Scenario: Not at the first meeting
- **GIVEN** one offline player meeting Caridad for the first time at 22:00 under a clear sky
- **WHEN** the talk runs to its end
- **THEN** it holds her greeting and *El queroseno*'s offer and no lesson line

### Requirement: Three finds of Polaris
Each player SHALL have their own count of finds, 0 to 3, kept for the run. A pick of Polaris in the sky panel SHALL count one find when that player's last find was at least two in-game hours (60 s) before (any first find counts), so the three may fall on one night or on several. The third find SHALL lift that player's Navegación two levels at once and make Navegación one of their own skills for the rest of the run (endings-progression "A skill taught by a lesson"). A pick of any other star SHALL count nothing and hold that player for one in-game hour (30 s): no ask from her and no sky from her charts opens for them until it passes. In front of her, her answer names the mistake: one of the pole's guardians (Kochab, Pherkad) `caridad_leccion_wrong_guard`, one of the brightest stars (Capella, Vega, Deneb, Dubhe, Alioth, Alkaid) `caridad_leccion_wrong_bright`, any other `caridad_leccion_wrong`; each find has her line: the first `caridad_leccion_found_1` (with or without her charts, see below), the second `caridad_leccion_found_2`, the third `caridad_leccion_found_3`. With her charts the player says the result in a bubble on their own screen: a find, a wrong pick, too soon, or clouds, in Cuban speech. A player with three finds may still look; Polaris then counts nothing and they say they know where it is. Solo: one player makes all three finds.

#### Scenario: Solo, the whole lesson in one night
- **GIVEN** one offline player with Navegación 0 and no finds, at Caridad's side at 21:00 under a clear sky
- **WHEN** they point at Polaris there, again with her charts at 23:00, and again at 01:00
- **THEN** after the first they hold `cartas_de_caridad`, after the second their count is 2, and after the third their Navegación is 2 and stops at 5

#### Scenario: Too soon
- **GIVEN** a player whose last find was at 21:00
- **WHEN** they use her charts at 22:30, and again at 23:00
- **THEN** at 22:30 no sky opens and they say the wait line; at 23:00 the sky opens

#### Scenario: A guardian
- **GIVEN** a player at Caridad's side with the sky panel open from her ask
- **WHEN** they point at Kochab
- **THEN** her answer is `caridad_leccion_wrong_guard`, their count is unchanged, and she does not ask them again until 30 s have passed

#### Scenario: Polaris after the third
- **GIVEN** a player with three finds
- **WHEN** they look with her charts at night and point at Polaris
- **THEN** their count and Navegación are unchanged and they say they know where it is

### Requirement: Caridad's charts
The first player of the run whose find is made in front of Caridad SHALL get her charts (`cartas_de_caridad`): into their inventory, or at her feet when it is full; her answer to that find is `caridad_leccion_found_1` with the charts. Any later first find in front of her gives none and her answer says one of their people already holds them. Her charts SHALL chart like the charts (the Gulf Stream route's charts, the map) and SHALL have one use, "Mirar el cielo", which at night under a clear sky opens the sky panel for whoever holds them, anywhere, with no shapes drawn; a pick there counts for that player as in front of her. By day or in rain the use is refused with its own words; under the norte's clouds the player says so and no sky opens. The plain charts (`charts`) are unchanged. Her charts are never island loot, have no trade value and are lost overboard like paper. Solo: the one player gets them at the first find and finishes with them.

#### Scenario: Her charts teach a teammate
- **GIVEN** a host whose player made the first find and a client whose player never talked to Caridad, holding her charts, at night under a clear sky
- **WHEN** the client's player uses "Mirar el cielo" and points at Polaris
- **THEN** the client's player has one find and the host's player still has one

#### Scenario: One set of charts
- **GIVEN** a party whose host player already got her charts
- **WHEN** a second player makes their first find in front of her
- **THEN** no second `cartas_de_caridad` appears and her answer says their people already hold them

#### Scenario: A full pack
- **GIVEN** one offline player whose inventory has no room, at their first find in front of her
- **WHEN** the find counts
- **THEN** `cartas_de_caridad` lies at her feet

#### Scenario: By day
- **GIVEN** one offline player holding her charts at 10:00
- **WHEN** they try "Mirar el cielo"
- **THEN** the use is refused with "Las estrellas salen de noche." and no sky opens

### Requirement: The night sky panel
The sky panel SHALL show the northern sky as seen from the Straits (24° N): Polaris at the pole; the Big Dipper, Cassiopeia, the Little Dipper, Capella, Vega and Deneb at their true places, each drawn by its brightness; faint stars from the run seed, never within six degrees of the pole; and the sea below the horizon, which hides every star under it. The sky SHALL turn 15° an in-game hour around Polaris, from an orientation set by the run seed, so the Dipper may be under the sea, and SHALL keep turning while the panel is open. Each opening SHALL aim the view a little differently, so Polaris is not at the same place on the panel twice. The arrows (the gamepad's pad) move a highlight to the nearest star in that direction (it starts on the brightest star in view that is not Polaris), interact points at the highlighted star and closes the panel, and pause closes it with nothing picked. Opened by her first ask to a player, the panel draws the Dipper's and Cassiopeia's shapes and a line from the pointers toward the pole (from Cassiopeia's middle star when the Dipper's pointer is under the sea); opened by a later ask, the shapes only; opened from her charts, neither; never the Little Dipper's shape. Nothing in the panel changes the game: the pick is an ask to the host. The panel never pauses the run and closes when its player goes down, leaves the island or walks out of her reach (from her ask). Solo: the same.

#### Scenario: Polaris does not move
- **GIVEN** the sky of one opening
- **WHEN** it turns two in-game hours
- **THEN** Polaris is where it was and every other named star has turned 30° around it

#### Scenario: The Dipper under the sea
- **GIVEN** a first ask at a turn of the sky where Dubhe is below the horizon
- **WHEN** the panel draws
- **THEN** Dubhe is not drawn and the guide runs from Cassiopeia's middle star toward Polaris

#### Scenario: Never the same spot
- **GIVEN** two openings on the same night a minute apart
- **WHEN** both are drawn
- **THEN** Polaris sits at a different place on the panel in each

#### Scenario: Polaris is not the brightest
- **GIVEN** the star catalogue
- **WHEN** the named stars are compared
- **THEN** Capella, Vega, Deneb, Dubhe, Alioth and Alkaid are brighter than Polaris and Kochab is nearly as bright

#### Scenario: Pointing and closing
- **GIVEN** the panel open with a highlight on a star
- **WHEN** the player presses right, then interact
- **THEN** the highlight moved to the nearest star to its right, the pick of that star went to the host and the panel closed; pressing pause instead sends nothing

### Requirement: The lesson is the host's
The count of finds, the hold after a wrong pick and her charts SHALL be decided on the host. An opening of the sky (her ask or her charts' use) gives the player's peer the sky it may answer; the pick of a star is an ask. The host SHALL take a pick only from a player who can act, for the sky last opened for them tonight, of a star that sky holds, and, for a sky from her ask, standing within 3 tiles of her; it spends that sky. Any other pick changes nothing and is not answered. Her answers go to that player alone; the bubble lines are shown on that player's own peer. No message lets a client report a find or a level; a level reaches every peer through the practice state. Solo: one offline peer is the host and nothing is sent.

#### Scenario: A client points
- **GIVEN** a host and a client, the client's player at Caridad's side at night with the sky open from her ask
- **WHEN** the client points at Polaris
- **THEN** the host counts their first find, the client's player gets her charts, her answer plays on the client alone

#### Scenario: Picks that are not taken
- **GIVEN** a client whose sky was opened by her ask
- **WHEN** it sends a pick after walking out of her reach, a second pick after the first was taken, a pick of a star no sky holds, or a pick from the night before
- **THEN** the host changes nothing for any of them

#### Scenario: Solo, nothing sent
- **GIVEN** one offline player
- **WHEN** they are asked, point at Polaris and get her charts
- **THEN** every step ran on their one peer with no network message

### Requirement: Ramón on the mangrove key
When island 3 of a run is the mangrove key (`mangrove_maze`) instead of the first reef, Ramón SHALL stand on it as he does on the first reef: on the free dry cell beside the hardwood hammock (`hamaca_dura`) that a player can walk to from the landing, never in the roots, and on no other mangrove island number. *Las nasas* SHALL work there exactly as on the first reef, with his four `nasa_de_ramon` laid in the shallows beside the mangrove within 14 tiles of him, 4 apart, and a moray 2 tiles from each of the first two, all only once the favour is asked; when too few such cells fit, the traps SHALL still go down, first without the roots beside them and then without the spacing. His first reef keeps its own placement and traps. His lines about the traps SHALL name no reef, so they fit either island. Solo: one player mends his trap, hauls the four and rides La Esperanza II from the mangrove.

#### Scenario: Solo, the traps by the roots
- **GIVEN** one offline player on a journey whose island 3 is the mangrove key, who has mended Ramón's trap there
- **WHEN** his thanks end with the ask for *Las nasas*
- **THEN** four traps lie in the shallows within 14 tiles of him, each one a player can wade to, and two morays lie 2 tiles from two of them

#### Scenario: Solo, the hand-over on the mangrove
- **GIVEN** that player holding the four traps
- **WHEN** they complete the hold on Ramón
- **THEN** the flag `ramon_las_nasas_done` is set and La Esperanza II is moored on the shore water nearest him, his to carry

#### Scenario: Nobody asks
- **GIVEN** a run whose island 3 is the mangrove key
- **WHEN** nobody talks to Ramón there
- **THEN** no trap and no moray of his is laid, and the island keeps its own loot and creatures

#### Scenario: The first reef is unchanged
- **GIVEN** a run whose island 3 is the first reef
- **WHEN** Ramón is placed
- **THEN** he stands beside the lobster traps as before, and his traps go down at the reef's edge

### Requirement: El trato del capitán
When a whole-party capture plays `la_captura` and a captured, standing player carries Caridad's letter, the host SHALL let the letter decide the plea: Rodríguez reads the envelope, knows Caridad's hand from the margins of the navigation textbook on his bridge, the letter's carrier answers him, and he hands the letter back and lets the party go on as a passed plea does, with everything it carries, closing with his off-to-port line and an acta line in formal Spanish. Lines address one player in the singular and two or more in the plural. Every peer sees the same lines, and one player plays it alone.

#### Scenario: Solo with the letter
- **GIVEN** a solo player with no background, carrying Caridad's letter and a lighter, captured on island 2 for the first time in the run
- **WHEN** the scene plays
- **THEN** Rodríguez reads the envelope and names the teacher at the lighthouse, the player answers in the singular, he hands the letter back with his acta line, and the player lands on island 3 still holding the letter and the lighter

#### Scenario: The carrier answers
- **GIVEN** a host and a client captured together, neither with a plea, the client's player carrying the letter
- **WHEN** the scene plays
- **THEN** both peers show the same lines in the plural, and the player's line is spoken by the client's player

### Requirement: The captain's favour is once
Rodríguez's favour SHALL happen once a run (run flag `captura_trato`, seen by every peer) and never in place of a better outcome: Marisol's release comes first, and a captured, standing Maestro or Médico with morale 60 or more pleads instead while a plea can still let the party go (its one release is unspent and no guard's dinghy was stolen), keeping the favour for a later capture. A later capture of a party that still carries the letter, when no plea can let it go, hears him say the favour is paid, and its outcome is decided as without the letter. The final crossing still ends in *Devuelto*. The same holds with 1 player.

#### Scenario: Once a run
- **GIVEN** a solo run whose player used the favour on island 2, was let go to island 3 and still carries the letter
- **WHEN** the player is captured again on island 3, on that visit
- **THEN** the scene opens with the second-capture line, Rodríguez says the favour is paid, and the player is set down on island 3 without their fire sources (a second capture on one visit), still holding the letter

#### Scenario: A plea that passes goes first
- **GIVEN** a solo Médico with morale 65 carrying the letter
- **WHEN** they are captured
- **THEN** the Médico's plea plays, the party is released at the next island, and `captura_trato` stays unset

#### Scenario: Marisol goes first
- **GIVEN** a solo run with Marisol in the party, the player carrying the letter, captured for the first time
- **WHEN** the scene plays
- **THEN** Rodríguez softens toward Marisol and releases the party, and `captura_trato` stays unset

#### Scenario: The flag reaches every peer
- **GIVEN** a host and a client, the client's player carrying the letter, both captured with no plea
- **WHEN** the scene ends
- **THEN** `captura_trato` is set on the host and on the client

### Requirement: El loco de la radio
El loco de la radio SHALL be a minor NPC (no quest, no trade) who stands at the radio cave of the rocky key on every run and talks: handwritten lines in Spanish first, in the Cuban voice, with an English translation that keeps the slang, of Radio Bemba gossip read out as news, satire of the radio on both sides of the Straits and of daily shortages, and the weather he swears is coming. No real people and no invented quotes. With exactly 1 player, offline, the lone player can talk to him.

#### Scenario: Solo hears the news
- **GIVEN** a 1-player run, offline, landed on island 4 `rock_colony`
- **WHEN** the player talks to El loco de la radio at the cave
- **THEN** he answers with one of his lines, in the player's language

### Requirement: La familia de Bahamas
Rosita (`npcs/rosita.tres`), the grandmother of a Cuban family that stayed on the storm key, SHALL stand at the door of the family's house on every storm key and talk with a handwritten talk (`dialogue/rosita_talk.tres`), Spanish first in the Cuban voice with the English kept for the slang: while the hurricane is warned she warns it is coming, says where to shelter (her house or a hole dug in the dune), asks whether there is a raft and says where a loose one is tied, and asks for a hand tying the family's boat down, since her husband will take the party off the key in it once the storm has passed; while it blows she calls the party in; after it, she talks of the family and of the key, and of the boat: ready for them when it was tied, gone with the storm when it was not. No trade; no real people. She shelters in her house and takes no harm from the storm. With exactly 1 player, offline, the lone player hears her the same way.

#### Scenario: Solo hears the warning
- **GIVEN** one offline player who has just landed on the storm key
- **WHEN** they talk to Rosita before the hurricane comes in
- **THEN** her lines say the storm is coming, where to shelter and, if there is a raft and it is loose, where to tie it

#### Scenario: Her lines read right
- **GIVEN** Rosita's talk
- **WHEN** its lines are checked
- **THEN** every line has Spanish and English text, holds no digits, fits four rows, and the Spanish uses the spoken contractions

#### Scenario: Solo hears of the boat after the storm
- **GIVEN** one offline player on the storm key who tied the family's boat down before the hurricane
- **WHEN** they talk to Rosita after the hurricane has passed, until she has said each of her lines once
- **THEN** one of her lines says her husband will take them to the last bar in the boat; had the boat been lost, one would say the storm took it

### Requirement: An NPC a chain variant leaves out
An NPC that an island's chain variant lists as absent SHALL not stand on that island, whatever its spawn rules say: no peer places it, nobody can talk to it there, and nothing it gives on a talk (its quests, favours, lessons or gifts) starts there. On the chain's standard island it stands by its rules as before, and the variant changes nothing about it on any other island. With exactly 1 player, offline, the same holds.

#### Scenario: Caridad is not at the dark lighthouse
- **GIVEN** a 1-player run, offline, on island 4 `lighthouse_caridad`, variant `apagado`
- **WHEN** the island's NPCs are placed
- **THEN** Caridad is not placed and no peer shows her

#### Scenario: Caridad keeps the standard lighthouse
- **GIVEN** a 1-player run, offline, on island 4 `lighthouse_caridad`, the standard variant
- **WHEN** the island's NPCs are placed
- **THEN** Caridad stands by the keeper's house as before

#### Scenario: A client sees nobody in the house
- **GIVEN** a host and a client on the dark lighthouse
- **WHEN** the host places the island's NPCs
- **THEN** neither peer shows Caridad

### Requirement: Boarding lines
A companion that boards a route SHALL call out the next line of its dialogue state `board_<route id>` when its dialogue has one, before its body leaves the island, so every peer sees it. Tomás has `board_almendron` ("¿En almendrón? Eso es otra cosa: los carros americanos no se hunden, los hunden."), and Marisol two lines of her own.

#### Scenario: Solo with Tomás
- **GIVEN** a 1-player run, offline, with Tomás joined on his reef cay, both beside the ready almendrón
- **WHEN** the player starts it
- **THEN** Tomás rides along and calls out his almendrón line

### Requirement: A standing NPC never stands on scenery
When the host chooses the cell of a standing NPC, and when a role chooses a free cell for a box, a sign or a pick-up, a cell that holds scenery (the island's decor, such as a starter POI's ghost net or haul-out) SHALL count as taken, like the palms, the pick-ups and the raft site. Solo alternative: none needed.

#### Scenario: Papo beside the rollers
- **GIVEN** a generated reef whose launch lies on the water beside the haul-out
- **WHEN** the host stands Papo beside the launch
- **THEN** Papo stands on a dry cell within 3 tiles of the haul-out that is not the haul-out's own cell

### Requirement: Doctor Alfredo on the rocks
Doctor Alfredo SHALL stand on island 5, a reef cay, when the companion lot picks him (chance 0.2), on the free rock cell nearest the landing that a player can walk to, at most once a run. The first talk SHALL play his greeting and joining lines which end with the question of taking him along ("Taking a companion along"), and on a yes he SHALL join the party. He SHALL not run. His lines, rule, skills, need and ending roles SHALL be data (`npcs/alfredo.tres`, `dialogue/alfredo_*.tres`).

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on his reef cay in a run whose lot picked him
- **WHEN** they talk to the old man on the rocks
- **THEN** they hear his greeting and his warning about his heart, and on "Vente conmigo" he walks after them

### Requirement: The médico
A night's rest beside Doctor Alfredo SHALL heal 60 health, twice Dayana's. While a living companion with IDENTIFY_PLANTS stands within its skill range of a player, that player's item card SHALL show an unknown plant's notes and drop its unknown note, on every peer, read from the synced bodies.

#### Scenario: The manzanillo
- **GIVEN** one offline player holding a manzanillo
- **WHEN** they read its card beside the doctor, and then twenty tiles from him
- **THEN** the first card says what it is and the second does not

### Requirement: The daily pill
A companion with a daily item SHALL carry a count of it (`doses` in the state contract: an int; absent means none), synced to every peer; Doctor Alfredo SHALL join with 3 `pastillas_vencidas` and hold at most 7. At each dawn ashore with the party the host SHALL take one, or with none take 20 health; while it has none it SHALL not heal by itself and its badge SHALL say "Sin pastillas". A player holding the item SHALL hand one over through its talk point; a "there is not one left" that the companion had still to say is then dropped. Mirta and Tito SHALL sell the pills.

#### Scenario: Out of pills
- **GIVEN** one offline player with the doctor and no pills left
- **WHEN** dawn comes
- **THEN** he loses 20 health, says so, and his badge asks for pills

#### Scenario: The client hands them over
- **GIVEN** a host and a client, and the client's player holding expired pills beside the doctor
- **WHEN** they talk to him
- **THEN** the host takes one and every peer sees his count rise

#### Scenario: Solo, handed over in time
- **GIVEN** one offline player with the doctor, who has just run out and has not said so yet
- **WHEN** they hand him a pill
- **THEN** he thanks them, and does not say afterwards that none is left

### Requirement: No long swim
A companion SHALL refuse a swimmers' route whose swim (its shortest length at the crossing's scroll) is longer than its longest swim; Doctor Alfredo's is 20 tiles, so he refuses the binoculars swim and the dolphins.

#### Scenario: The binoculars swim
- **GIVEN** one offline player with the doctor beside them
- **WHEN** they launch the binoculars swim
- **THEN** the launch prompt named him, he calls out his refusal and he stays

### Requirement: Marisol under the palm
Marisol SHALL stand on island 1, the sandbar, when the companion lot picks her (chance 0.2), on the free dry cell nearest the island's last palm that a player can walk to; an island with no palm SHALL use the landing rule. The first talk SHALL play her greeting and joining lines which end with the question of taking her along ("Taking a companion along"), and on a yes she SHALL join the party. Her thirst SHALL drain at 1.5 times the players' rate. Her lines, rule, needs and ending roles SHALL be data (`npcs/marisol.tres`).

#### Scenario: A lone balsera meets her
- **GIVEN** one offline player on the sandbar in a run whose lot picked her
- **WHEN** they talk to the woman under the palm
- **THEN** they hear her greeting and her warning that she cannot swim, and on "Vente conmigo" she walks after them

### Requirement: Marisol rides only what floats under her
A companion SHALL refuse a route whose vessel is not on its list, or a swimmers' route when it cannot swim; Marisol's list SHALL be the raft, the boat and the car. When a launch leaves a companion that stands within the boarding radius because it refuses that vessel, every peer SHALL see it call out its `refuse_vessel` line, or the one it has for that route (`refuse_<route id>`), and the launch prompt SHALL name it as staying.

#### Scenario: The dolphins
- **GIVEN** one offline player with Marisol beside them
- **WHEN** they launch on the dolphins
- **THEN** she calls out that seven months along she does not swim, and she stays

### Requirement: A broken vessel and a companion who cannot swim
When a companion that cannot swim, or must be carried, lands from a crossing whose vessel broke, the host SHALL count what could hold it up: a broken raft's inner tubes that no rider clung to, and each living rider wearing a float of their own. Companions of that crossing SHALL take them one each in the order they joined; one left with none SHALL drown at sea.

#### Scenario: One tube to spare
- **GIVEN** a lone player and Marisol on a raft that broke with one inner tube left over
- **WHEN** the next island loads
- **THEN** she lands beside the player

#### Scenario: Nothing left
- **GIVEN** a lone player and Marisol on a raft that broke with no tube left over and no float worn
- **WHEN** the next island loads
- **THEN** she is dead, and her ending role is the one for a lost companion

#### Scenario: Somebody left on an earlier island
- **GIVEN** a lone player, Marisol left behind after an earlier crossing, and Dayana, who must be carried, on a raft that broke with one inner tube left over
- **WHEN** the next island loads
- **THEN** Dayana takes the tube and lands beside the player

### Requirement: The captain softens toward Marisol
A whole-party capture scene SHALL open, once a run, with the captain softening when Marisol travels with the party (`companion_marisol_alive`): he sees she is pregnant, she speaks, and he releases the party at the next island with nothing taken, writing in formal Spanish that the boat was empty. It SHALL set `captura_previa` and `captura_marisol`, and a later capture SHALL play as before.

#### Scenario: The first capture with her
- **GIVEN** one offline player with Marisol caught by a squad
- **WHEN** the scene plays
- **THEN** the captain lets them go, the party lands on the next island and Marisol stands there with them

#### Scenario: The second capture
- **GIVEN** a party that was let go once for Marisol
- **WHEN** it is caught again
- **THEN** the scene opens with the captain remembering them and plays its check

### Requirement: Companions go with a capture's outcome
When a capture's outcome moves the whole party (a release at the next island or a restart on the previous one), every living companion on the island SHALL go with it and land beside the first living player, instead of being left behind.

#### Scenario: Released together
- **GIVEN** a host and a client whose party has a companion, caught by a squad and released
- **WHEN** the next island loads on both peers
- **THEN** the companion's body stands there on both peers

### Requirement: Leaving Marisol behind
When the party leaves behind a companion whose block has a `left_behind_morale`, every living player's morale SHALL change by it once; Marisol's is -15.

#### Scenario: The lone player leaves her
- **GIVEN** one offline player at 80 morale with Marisol
- **WHEN** they launch on a route that leaves her
- **THEN** their morale is 65

### Requirement: Tania by the observation post
Tania SHALL stand on island 2, the coast cay, when the companion lot picks her (chance 0.25), on the free dry cell nearest the island's hut (the observation post) that a player can walk to from the landing, at most once a run. A spawn rule MAY ask to stand by the hut; an island with no hut SHALL use the landing rule. The first talk SHALL play her greeting and joining lines which end with the question of taking her along ("Taking a companion along"), and on a yes she SHALL join the party. Her lines, spawn rule, skills, need and ending roles SHALL be data (`resources/npcs/tania.tres`, `dialogue/tania_*.tres`).

#### Scenario: A lone balsero meets her
- **GIVEN** one offline player on the coast cay in a run whose lot picked her
- **WHEN** they talk to the woman by the post
- **THEN** they hear her greeting and her warning that she will not be captured, and on "Vente conmigo" she walks after them

### Requirement: Tania reads the patrol's log
A companion with PREDICT_PATROL_LOOP and no need SHALL show on its badge, on every peer, the seconds until the next patrol boat of its island is in sight ("Lancha en 1:20"), that it is here ("La lancha 'tá aquí"), or, in weather that keeps it in port, that it is there ("Lancha en puerto"), read from the boats' synced clock, state and vigilance; with no boat, nothing. A talk with it while a boat patrols SHALL play its `forecast_port` lines while the weather keeps it in port (nothing of the boat while the hurricane blows), its `forecast_anchored` lines while a boat lies at anchor with its crew in the water, its `forecast_here` lines while a boat is in sight, its `forecast_soon` lines when the boat is 45 s or less away, and else its `forecast_later` lines. A boat that is close or in sight SHALL come before her news; of any other she SHALL speak after her news, and make small talk after it.

#### Scenario: The launch away for half a minute
- **GIVEN** one offline player with Tania and a boat 30 s from its next pass
- **WHEN** the badges refresh
- **THEN** her badge says "Lancha en 0:30" and a talk warns that it comes soon

#### Scenario: Solo, the launch in front of them
- **GIVEN** one offline player with Tania while a patrol boat goes by
- **WHEN** they talk to her
- **THEN** she says it is there and to keep down, and not that it is coming

#### Scenario: Solo, no patrol in the rain
- **GIVEN** one offline player with Tania in a squall that keeps the boat in port
- **WHEN** the badges refresh and they talk to her
- **THEN** her badge says "Lancha en puerto" and she tells them to move while it stays there

#### Scenario: Solo, the crew has a swim all afternoon
- **GIVEN** one offline player with Tania, a boat at anchor with its crew in the water, and news she has not told
- **WHEN** they talk to her three times
- **THEN** she tells the news, then speaks of the swim and makes small talk, and the third time does so in other words

### Requirement: Found texts at twice the rate
While a living companion with a TEXT_FIND_RATE factor travels with the party, each found page but a one-off (`scaled_by_finds` false) SHALL be laid on its islands times that factor (rounded up; the best factor of the party).

#### Scenario: A second page
- **GIVEN** one offline player with Tania, and the caulking page already laid on one island
- **WHEN** a reef island with the empty raft loads
- **THEN** the page is laid there too

### Requirement: Tania will not be captured
While a patrol's squad rows in or stands ashore on its island, a companion that flees squads SHALL, decided by the host, run into the nearest water (shallows first) and stay there, losing 1 health a second, until a player talks it back; talked back, it SHALL stay out for the rest of that landing. The companion state contract SHALL carry `fled` (a bool; absent means not fled; any other type is no companion), synced to every peer. While fled its badge SHALL say "Se tiró al agua" before any other need but gone, and it SHALL board no route.

#### Scenario: The squad lands
- **GIVEN** one offline player with Tania when a squad rows in
- **WHEN** the host steps
- **THEN** she runs into the water, her health falls, her badge says "Se tiró al agua" and a raft now would leave her

#### Scenario: Fetched
- **GIVEN** Tania in the water while the squad is ashore
- **WHEN** the lone player wades out and talks to her
- **THEN** she comes out and does not run again until the next landing

#### Scenario: The client sees her flee
- **GIVEN** a host and a client, and a squad rowing in on the host
- **WHEN** the host steps
- **THEN** the client's badge shows her in the water without the client deciding it

### Requirement: El Viejo Tomás at the empty raft
El Viejo Tomás SHALL stand at the reef's empty raft on island 3, 4 or 5 when the companion lot picks him (chance 0.2), at most once a run. The first talk SHALL play his greeting and joining lines which end with the question of taking him along ("Taking a companion along"), and on a yes he SHALL join the party. He SHALL walk at half speed and drink 1.3 times a companion's thirst. His lines, rule, skill, need and ending roles SHALL be data (`npcs/tomas.tres`, `dialogue/tomas_*.tres`).

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on his reef cay in a run whose lot picked him
- **WHEN** they talk to the old man at the empty raft
- **THEN** they hear his greeting, which starts with a year, and on "Vente conmigo" he walks after them

### Requirement: He knows every way off
When a companion with REVEAL_ROUTES_ON_ARRIVAL joins on an island or lands with the party, the host SHALL mark every route the island offers as discovered, and the companion SHALL call out the routes it revealed by name on every peer, in that peer's locale. Nothing SHALL be called when no route was hidden.

#### Scenario: The client hears the routes
- **GIVEN** a host and a client on an island whose binoculars swim is hidden
- **WHEN** the client's player talks Tomás into the party
- **THEN** the host knows the swim and the client hears him name it

### Requirement: Ni muerto
Tomás SHALL ride only the boat, the turtle, the dolphins and the car; a raft, a board or a swim SHALL be refused with his refusal line, and a raft that leaves without him SHALL leave him behind. The one exception is the last island, which offers only rafts (La Esperanza II comes there only for whoever brings Ramón's four traps along): once somebody has insisted there ("He asks to stay"), he SHALL ride whatever vessel has room for him, and its launch prompt no longer names him.

#### Scenario: The raft
- **GIVEN** one offline player with Tomás beside them
- **WHEN** they launch the raft
- **THEN** the launch prompt named him, he calls out one of his two refusals, neither of which speaks of dying, and he is left behind

### Requirement: He asks to stay
A companion with a stay status SHALL take it on reaching the journey's last island, once a run, and ask to stay; while it holds it, it SHALL not walk or board and its badge SHALL say "Se quiere quedar". A talk SHALL insist: the status goes and every living player loses the companion's insist morale (Tomás: 20). What insisting buys is the trip: from then on the companion SHALL board the party's way off that island whatever vessel it is, within its seats, and his answer says so ("Voy, y hasta en balsa"). A route that takes the last living players off the island while it holds the status SHALL let it stay (STAYED, `companion_<id>_stayed`), with no morale cost.

#### Scenario: Insisting
- **GIVEN** one offline player with Tomás on the last island, asking to stay
- **WHEN** they talk to him
- **THEN** they lose 20 morale, he says that he will come "y hasta en balsa", the raft's launch prompt names nobody, and he boards the raft with them

#### Scenario: Letting him stay
- **GIVEN** one offline player with Tomás on the last island, asking to stay
- **WHEN** they leave without insisting
- **THEN** he waves them off and his fate is STAYED on every peer

### Requirement: Yusnavy on the rocks of a reef cay
Yusnavy SHALL stand on the reef cay of islands 4 to 5 that the companion lot picks for him (chance 0.25), on the nearest rock cell a player can walk to from the landing, at most once a run. The first talk SHALL play his greeting and joining lines which end with the question of taking him along ("Taking a companion along"), and on a yes he SHALL join the party. His lines, spawn rule, skill, status and ending roles SHALL be data (`resources/npcs/yusnavy.tres`, `dialogue/yusnavy_*.tres`).

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on the reef cay the lot picked for him
- **WHEN** they talk to the man on the rocks
- **THEN** they hear his greeting and his offer of stones and the rope, and on "Vente conmigo" he walks after them

### Requirement: Yusnavy's arm
A companion with a stone range SHALL, decided by the host each step, throw a stone at the nearest creature within that range that can be struck and is on to someone, at most once per its stone period, for its stone damage times its THROWN_DAMAGE factor (Yusnavy: 6 tiles, every 2.5 s, 1 x 3). A companion with ROPE_THROW SHALL haul the nearest living player in the water within its ability range (Yusnavy: 10 tiles) who is out of breath or chased by a creature onto the free dry cell nearest it, at most once per its rope cooldown (10 s). Each throw SHALL show one of its lines over it on every peer. Neither SHALL act while an active status turns its skills off, nor once it is dead.

#### Scenario: A crab goes for the lone player
- **GIVEN** one offline player with Yusnavy and a crab that goes for them within 6 tiles of him
- **WHEN** the host steps
- **THEN** the crab takes 3, and a second stone 2.5 s later kills it

#### Scenario: Out of breath in the water
- **GIVEN** one offline player out of breath in the water 6 tiles from Yusnavy
- **WHEN** the host steps
- **THEN** the player stands on dry ground beside him

#### Scenario: The client is hauled by the host
- **GIVEN** a host and a client, and the client's player out of breath in the water near Yusnavy
- **WHEN** the host steps
- **THEN** the host hauls it ashore and the client's own body follows

### Requirement: A night's rest for a companion
A crossing whose riders swim for more than a companion's swim line (Yusnavy: 20 tiles; the swim's length is the route's shortest duration times the crossing's scroll and the route's speed) SHALL give it its injury status on landing (Yusnavy: `brazo`, which turns his skills off). A status cured by a night's rest SHALL leave a companion at the first dawn after it was ashore with the party from nightfall; landing during the night SHALL NOT count. While such a status is active the companion's badge SHALL say it needs a night ("Necesita una noche") and a talk SHALL play its `rest_needed` lines.

#### Scenario: A swim and a night ashore
- **GIVEN** one offline player who swims a crossing with Yusnavy
- **WHEN** they land
- **THEN** his arm is sore, he throws nothing and his badge says "Necesita una noche", until the dawn after a night ashore

### Requirement: At most three companions a run
At most 3 companions SHALL stand in a run, Papo's wreck counted: a companion that has not stood yet this run SHALL stand only while fewer than 3 have.

#### Scenario: The wreck after three
- **GIVEN** a run in which three companions have already stood
- **WHEN** an island with the wreck loads
- **THEN** Papo does not stand

### Requirement: A talk state's variants
A dialogue MAY hold several entries of one state name, each with `conditions` and a `priority`. For the player who talks, the host SHALL play the highest-priority entry whose conditions hold for them; an entry with no conditions always holds, a tie goes to the first in the file, and with no player only the plain entries hold. A variant MAY reuse another entry's lines. The host SHALL send the chosen line ids to the talker's peer, as before. Solo alternative: none needed.

#### Scenario: The highest variant that holds
- **GIVEN** a state with a plain entry, a variant for Pescadores at priority 2, a variant for Médicos at priority 1 and another Pescador variant at priority 2 after the first
- **WHEN** a Médico talks, then a Pescador talks, then a player of another background talks, then the state is read with no player
- **THEN** the Médico hears the Médico variant, the Pescador the first Pescador variant, and the other player and the read with no player the plain entry

#### Scenario: Ramón's greeting about the trip
- **GIVEN** Ramón's dialogue
- **WHEN** its `greet` entries are read
- **THEN** there is a plain one and, among its variants, one gated by the run flag `rode_with_ramon` (escape-routes "Ramón remembers the trip"), which reuses his two lines about the blue raft

#### Scenario: A talk with no variants
- **GIVEN** an NPC dialogue whose states have one entry each, with no conditions
- **WHEN** its states are played
- **THEN** each plays its only entry, as before

### Requirement: Companions and the board
No companion SHALL board a board route: a board carries only the player who rigged it. A companion standing by that refuses the vessel SHALL call out its refusal for that route (`refuse_<route id>`) when its dialogue has lines for it, else its general refusal; Tomás and Marisol have lines for the board. The same holds with exactly 1 player.

#### Scenario: Marisol stays ashore
- **GIVEN** a solo player with Marisol beside them on the sandbar and a rigged board in the trade wind
- **WHEN** the player leaves on the board
- **THEN** Marisol calls out her board refusal and is left behind

#### Scenario: Tomás stays ashore
- **GIVEN** a solo player with Tomás beside them on his reef cay and a rigged board in the trade wind
- **WHEN** the player leaves on the board
- **THEN** Tomás calls out his board refusal and is left behind

### Requirement: A skipper talks at his moored boat
An NPC standing beside the carrier of a route he carries on that island SHALL talk from states named after the route: `<route>_greet` on a player's first talk with him there, `<route>_ready` while the talker meets the route's requirements, `<route>_chat` otherwise. Who met him at the boat SHALL be kept apart from his ordinary talk, and SHALL count as having met him, on that island, for his trade and for the choices his lines offer. When his boat sails he SHALL leave the island with it, on every peer. Solo alternative: none needed.

#### Scenario: Ramón at the cove, then on the reef
- **GIVEN** exactly one offline player who talked to Ramón at his boat in the cove and then rode it
- **WHEN** they talk to him by his traps on the first reef
- **THEN** he greets them by the trip and offers the trap favour, as at a first meeting

#### Scenario: He says when the price is in hand
- **GIVEN** a player who met Ramón at his boat
- **WHEN** they talk to him again carrying three nails
- **THEN** he says his ready line instead of his chat: by day to wait for the dark, at night to climb aboard

#### Scenario: Solo buys his rope at the cove
- **GIVEN** exactly one offline player who has only talked to Ramón by his boat and holds what the rope costs
- **WHEN** they pick the rope in his trade panel
- **THEN** the rope is theirs and he answers with his `trade_ok` line

### Requirement: An NPC rule may name a handmade island
An NPC's spawn rule SHALL be able to name handmade islands (`layout_ids`) beside chains (`chain_ids`); the rule holds on an island either list names, and on any island when both are empty. The content check SHALL refuse a name that is not an island.

#### Scenario: Ramón's cove rule
- **GIVEN** Ramón's rule that names the coast cay, island 2 and La Esperanza II
- **WHEN** the coast cay is island 2 and offers the boat
- **THEN** the rule holds there, and on no reef and no other island

### Requirement: Clean variants of swearing lines
Every shipped dialogue line and found text whose Spanish or English holds a swear word SHALL carry a hand-written clean variant in the same language that holds none. No other shipped text field (descriptions, tuning lines, signs) SHALL hold a swear word, the milder "cagá" and "hell" included. A line with no clean variant shows its normal text in both settings.

#### Scenario: A swearing line ships with its clean form
- **GIVEN** the shipped content
- **WHEN** every line and found text is scanned for the word list
- **THEN** each one that swears has a clean variant that does not

#### Scenario: A description never swears
- **GIVEN** the shipped content
- **WHEN** every field with no clean variant is scanned
- **THEN** none holds a swear word

#### Scenario: Alone with the setting on
- **GIVEN** exactly 1 player, offline, with "Sin malas palabras" ticked
- **WHEN** they drown and the summary shows any of the drowning lines
- **THEN** the line holds no swear word

### Requirement: Ramón on the rocky key
When island 3 of a run is the rocky key (`rock_colony`) instead of the first reef, Ramón SHALL stand on it as he does on the first reef: on the free dry cell beside the flotsam line (`flotsam_line`) that a player can walk to from the landing, and on no other rocky key island number. *Las nasas* SHALL work there exactly as on the first reef, with his four `nasa_de_ramon` laid in the shallows beside deep water, the reef flat or coral within 14 tiles of him, 4 apart, and a moray 2 tiles from each of the first two, all only once the favour is asked; when too few such cells fit, the traps SHALL still go down, first without the water beside them and then without the spacing. His first reef and his mangrove key keep their own placement and traps. A rocky key at island 4 and a mangrove key at island 4 have no Ramón. Solo: one player mends his trap, hauls the four and rides La Esperanza II from the rocky key.

#### Scenario: Solo, the traps off the stony beach
- **GIVEN** one offline player on a journey whose island 3 is the rocky key, who has mended Ramón's trap there
- **WHEN** his thanks end with the ask for *Las nasas*
- **THEN** four traps lie in the shallows within 14 tiles of him, each one a player can wade to, and two morays lie 2 tiles from two of them

#### Scenario: Nobody asks on the rocky key
- **GIVEN** a run whose island 3 is the rocky key
- **WHEN** nobody talks to Ramón there
- **THEN** no trap and no moray of his is laid, and the island keeps its own loot, creatures and El Loco

#### Scenario: Not on island 4
- **GIVEN** a run whose island 4 is the rocky key or the mangrove key
- **WHEN** the island's people are placed
- **THEN** Ramón is not among them

### Requirement: Rosita and the bed
Once the hurricane has passed, one of Rosita's chat lines SHALL offer her bed: "Si 'tás molío, acuéstate en mi cama. Duerme un día entero, que aquí nadie te apura. Mañana sales como nuevo." ("If you're worn out, lie down in my bed. Sleep a whole day, nobody's rushing you here. Tomorrow you'll leave good as new."). Once any player of the run has slept a whole day in the family's bed (the run flag `cama_familia_dormida`, set by the host and told to every peer), her talk SHALL say "¿Ves? Un día en mi cama y cualquiera sale como nuevo. Quédate, mijo. Aquí no hay cola, ni libreta, ni CDR. Na' más el ciclón, y ese siempre se va." ("See? A day in my bed and anybody's good as new. Stay, mijo. No lines here, no ration book, no block committee. Just the hurricane, and that one always leaves."). It SHALL then end on the chair: "Esa silla de afuera no es de nadie. El que se sienta, se queda: aquí se le acaba el viaje. Y si vienen varios, se sientan to's o ninguno, que yo no parto familias." ("That chair outside is nobody's. Whoever sits, stays: the journey ends here. And if there's more than one of you, everybody sits or nobody does: I don't split up families."). Any of the party may have slept there, so she speaks of the bed and not of the one who hears her. Her words SHALL change nothing in the run: only the chair does ("The chair on the family's porch"). Solo: the one player hears the offer and, after their day in the bed, the invitation.

#### Scenario: Solo, the offer and the invitation
- **GIVEN** one offline player on the storm key after the hurricane, who has met Rosita
- **WHEN** they talk to her until she has said each of her lines, then sleep a whole day in the bed and talk to her again
- **THEN** her lines before included the offer, and her talk after says the invitation and ends on the chair

#### Scenario: Before the storm passes
- **GIVEN** one offline player on the storm key while the hurricane is warned
- **WHEN** they talk to Rosita
- **THEN** none of her lines offers the bed

### Requirement: El Chino hides in the mangrove's roots
El Chino SHALL also stand on a mangrove key, either look, when the party lands there before he has stood anywhere else that run and while fewer than three companions have stood. He stands in the roots, on the free root cell nearest the hideout's anchor that a player can walk to. Where the companion lot places him is unchanged (the coast cay, island 2), so a run that met him there finds the hideout empty. He joins on a talk. Solo: one player meets him and he joins them.

#### Scenario: Solo, hiding in the roots
- **GIVEN** one offline player in a run whose companion lot did not pick El Chino
- **WHEN** the party lands on the mangrove key as island 3
- **THEN** El Chino stands on a root cell one cell from the hideout's anchor, and a talk with him has him join

#### Scenario: Solo, met on the coast cay first
- **GIVEN** one offline player in a run whose companion lot stood El Chino on the coast cay
- **WHEN** the party lands on the mangrove key as island 3
- **THEN** nobody stands at the hideout, and its stash lies there

#### Scenario: Three companions already
- **GIVEN** a run in which three companions have stood before the party reaches the mangrove key
- **WHEN** the party lands there
- **THEN** El Chino does not stand at the hideout

#### Scenario: A client sees him
- **GIVEN** a host and a client (with 1 player the host's own placement is the whole case)
- **WHEN** the party lands on the mangrove key with El Chino at the hideout
- **THEN** the client shows him at the host's position under the same node name

### Requirement: A rule that stands its NPC in the roots
A spawn rule MAY name the mangrove roots among the terrains its NPC stands on, and the host SHALL then stand the NPC on the nearest free cell of those terrains, roots included. A rule that names no terrain SHALL still stand its NPC on dry ground only, never in the roots, and a rule that names only dry terrains stands it where it stood before. Solo: the same with one player.

#### Scenario: Roots named
- **GIVEN** a generated mangrove key and a rule naming the roots beside a POI anchored in the roots
- **WHEN** the host picks the NPC's cell
- **THEN** it is a root cell one cell from the anchor

#### Scenario: No terrain named
- **GIVEN** the same key and a rule naming no terrain beside the same POI
- **WHEN** the host picks the NPC's cell
- **THEN** it is dry ground, never a root cell

### Requirement: El Chino's greeting in the roots
On the mangrove key El Chino's greeting SHALL open with a line of its own about hiding in the roots from the launch, the rest of his greeting unchanged. Anywhere else his greeting plays as before. Solo: the one player hears it.

#### Scenario: Solo, the roots
- **GIVEN** one offline player on the mangrove key with El Chino at the hideout
- **WHEN** they talk to him for the first time
- **THEN** his first line speaks of the roots, and his other greeting lines follow

#### Scenario: Solo, the scrub
- **GIVEN** one offline player on the coast cay with El Chino in the scrub
- **WHEN** they talk to him for the first time
- **THEN** his greeting opens as before

### Requirement: El Chino waits crouched
While El Chino stands waiting to be met, on the coast cay or in the roots, every peer SHALL draw him crouched, in his own look's crouch frame. His figure in the talk panel SHALL stand. Once he joins, the companion who walks with the party SHALL be drawn standing, as every companion is. This is drawing only: where he stands and what he does are unchanged. Solo: the one player sees him crouched.

#### Scenario: Solo, crouched in the scrub
- **GIVEN** one offline player on the coast cay with El Chino standing there
- **WHEN** his figure is drawn
- **THEN** it is his look's crouch frame, and the talk panel shows his standing frame

#### Scenario: He stands up to walk
- **GIVEN** the same player after El Chino joined them
- **WHEN** the companion walking with the party is drawn
- **THEN** it is drawn in his standing look

### Requirement: The Special Period diary
*El diario del Período Especial* SHALL be a handwritten found text of four pages: a teacher's diary of what her family ate in 1993 (a sixteen-hour blackout, milordo, grapefruit steak, the Chinese bicycle). A read shows the next page, and the first again after the last. One lies beside the hardwood hammock, the mangrove key's old camp, on every mangrove key the party reaches. The same with one player offline.

#### Scenario: A day at a time
- **GIVEN** one offline player at morale 40 who never read the diary, on a mangrove key
- **WHEN** they pick up the diary beside the hammock and read it twice
- **THEN** the first read opens the blackout page, the second the milordo page, and their morale is 50

### Requirement: The envelope of three generations
*El sobre de tres generaciones* SHALL be a handwritten found text of five pages read all in order: letters from 1965 (Camarioca), 1980 (Mariel) and 1994 (the base), a 2017 note (wet foot, dry foot ended) and an unsent visa-lottery form, with first names only. It lies beside the keeper's house or the mangrove's hardwood hammock, each with a 40% chance on the island that reaches it, on at most one island a run. The same with one player offline.

#### Scenario: Once a run
- **GIVEN** a run whose roll comes up beside the hammock of the mangrove key on island 3
- **WHEN** the party reaches a lighthouse key on island 4 whose roll also comes up
- **THEN** the envelope lies only beside the hammock

### Requirement: A buried companion's body
A companion who dies ashore SHALL still lie where it fell, offering nothing, until its grave is closed; then the host SHALL take its body away, so it is gone from every peer and its badge with it. Its record keeps its fate (`DIED`) for the endings. A companion lost at sea keeps its record as it is: the washed-up body is the grave's own figure, never a companion body. Solo: the same with one player.

#### Scenario: Solo, Alfredo buried
- **GIVEN** one offline player and Alfredo dead on the sand, his body lying there
- **WHEN** his grave closes
- **THEN** no companion body of his stands, and his fate is still `DIED`

### Requirement: The bale's owners come looking
A smugglers file that names a run flag to come for SHALL make its crew turn up only in a run where that flag is set, instead of on the run's own roll at the file's chance, and never again once the run carries the file's met flag. The bale's owners (`lancheros_del_fardo`, "Los del fardo") come for `set_piece:the_bale:agarrado`: they SHALL stand on a beach of every island the party reaches after the bale was taken (any chain or drawn island; an island with no beach has no place for them), hidden by day and ashore by night as the smugglers are, until they have met the party. When they leave after meeting it (paid, done robbing, or at dawn after being seen) the host sets `set_piece:the_bale:cerrado`. A crew whose talk has an arrival notice tells every player on the island when its boat comes ashore: «Una lancha sin luces varó en la playa. Vienen por su fardo.»; the run's own smugglers have none. One offline player is looked for exactly as four are.

#### Scenario: Nobody comes without the bale
- **GIVEN** one offline player on a run that never took the bale
- **WHEN** any island's people are stood
- **THEN** the bale's owners stand nowhere

#### Scenario: Solo hides and they come again
- **GIVEN** one offline player who took the bale and stays hidden all night on the next island, where the owners stand
- **WHEN** dawn comes and the player reaches the island after it
- **THEN** the owners stood unseen and are stood again on that island

#### Scenario: Their arrival is told
- **GIVEN** one offline player on an island where the owners stand, at dusk
- **WHEN** night falls and their boat comes ashore
- **THEN** the player reads their arrival notice once

#### Scenario: Met once, never again
- **GIVEN** a run whose player met the owners, who left at dawn
- **WHEN** the next island's people are stood
- **THEN** the run carries `set_piece:the_bale:cerrado` and the owners stand nowhere

### Requirement: The bale's owners: rob or trade
The bale's owners SHALL decide the deal or the robbery by the smugglers' rule (npcs-dialogue "The smugglers": seen within 5 tiles, never a hidden player or one under water; the island's roll, half and half; a Músico in the party or El Chino along always gets the deal). On the deal their price SHALL be the file's price item, one bale: a player carrying it who talks to them hears the offer and is then offered "Dar el fardo"; their next talk hands over one bale and nothing else, sets the run's tow flag `fardo_tow` (the next crossing towed by the boatman's tow rule with the file's cut, 60%, once) and the dealt flag, and they shove off. A player without the bale hears that there is no deal without it and loses nothing. The robbery is the smugglers' (npcs-dialogue "The smugglers' robbery"), and takes the bale with everything else. Solo: one player can trade alone, and can hide or run as from the smugglers.

#### Scenario: Solo trades the bale for the tow
- **GIVEN** one offline player carrying the bale, 3 coconuts and a keepsake, who has heard the owners' offer on a deal night
- **WHEN** they talk to them again
- **THEN** the bale is gone, the coconuts and the keepsake stay, the tow flag `fardo_tow` is set and the owners leave

#### Scenario: No bale, no deal
- **GIVEN** one offline player who dropped the bale, talking to the owners on a deal night
- **WHEN** they talk twice
- **THEN** they hear that there is no deal without the bale, nothing is taken and no tow flag is set

#### Scenario: Robbed with the bale
- **GIVEN** one offline player carrying the bale and 2 ropes, 3 tiles from the owners on a robbery night
- **WHEN** the robbery time passes with the player still there
- **THEN** the bale and the ropes are gone, the player is alive and the owners leave

### Requirement: The smugglers' deal and price are plain to every player
The next talk with a crew that has made its offer hands over the price, so the prompt over them SHALL read the pay words ("Pagar el viaje") on the screen of the player who heard it, host or client, while that player carries something they would take. A player who has not heard the offer keeps the ordinary talk words. A deal companion (El Chino) guarantees the deal only while alive and with the party: one dead, left behind or lost at sea does not.

#### Scenario: A client hears the offer
- **GIVEN** a host and a client carrying 2 rope, and a crew that deals tonight
- **WHEN** the client talks to them once
- **THEN** nothing is taken, and the client's prompt reads "Pagar el viaje" while the host's own player's does not

#### Scenario: Solo, El Chino lost at sea
- **GIVEN** one offline player with no deal background whose El Chino was lost at sea
- **WHEN** a crew sees them
- **THEN** the island's own roll decides between the deal and the robbery

### Requirement: Met again after a dropped connection
A peer SHALL count an NPC as met from any talk it hears, not only the first, so a player who takes their body back on a new connection gets the trade window, and the prompts that say an item will be handed over, after one more talk.

#### Scenario: Back at Ramón's
- **GIVEN** a client who met Ramón, dropped and took their body back
- **WHEN** they talk to him to the end
- **THEN** the trade window opens

### Requirement: Talk about a sign that was read
A POI MAY name NPCs who talk about its sign, in order. Once a player has read that sign on this island (island-generation "A POI's sign rewards its reading"), the host SHALL start one exchange as soon as that reader, alive, standing, able to speak, not held and on the island, is within 8 tiles of the first named NPC with a living body there, standing or in the party. The exchange plays the lines of that NPC's dialogue state `call_sign_<poi id>` in order, the NPC's over the NPC and the player's over the reader, once a run for each POI. It changes no meter, status, flag or item, and Tomás's last line holds whether he still asks to stay or has already been talked round. At the piling (`el_pilote`) the order is El Viejo Tomás, then Ramón. With exactly 1 player, offline, the lone player is the reader and says the player's line.

#### Scenario: Solo with Ramón on the bar
- **GIVEN** one offline player on a final bar with the piling, Ramón standing there and no Tomás
- **WHEN** they read the board, close the note and come within 8 tiles of Ramón
- **THEN** Ramón says "Antes, con un pie ahí arriba ya eras americano.", the player "¿Y ahora?" and Ramón "Ahora eres un tipo parado en un pilote.", and reading the board again starts nothing

#### Scenario: Solo with Tomás asking to stay
- **GIVEN** one offline player on a final bar with the piling, Tomás asking to stay and Ramón standing there
- **WHEN** they read the board and come within 8 tiles of Tomás
- **THEN** Tomás speaks first and last with the player's answer between, Ramón says nothing about it, and Tomás still asks to stay

#### Scenario: Out of earshot it waits
- **GIVEN** a player who has read the board and stands more than 8 tiles from the speaker
- **WHEN** time passes
- **THEN** nobody speaks until they come within 8 tiles

#### Scenario: Nobody has read the board
- **GIVEN** a player beside Ramón on the bar with the board unread
- **WHEN** time passes
- **THEN** no exchange starts

### Requirement: The other balseros' camp
A standing NPC with a balseros file SHALL be a group: the one who talks, and one or two mates drawn from the file's looks, the number and the looks drawn from the run seed, the same people on every island they camp on. *Los otros balseros* (`otros_balseros`) SHALL camp from island 2 to island 5 on the islands where the set piece `balseros_camp` rolls (50%, its own dice, never at run seed 0), always on the coast cay's fishing village, on at most two islands a run and never on the last. They stand on the beach or the dune, as near a palm as keeping twelve tiles from everybody else allows, the mates within 4 tiles, beside a pile of what they have: 2 inner tubes, 2 coconuts and 2 driftwood. The first time they see a visible player within 8 tiles they call out, once an island. The camp is the same for one offline player as for four.

#### Scenario: Solo meets the camp
- **GIVEN** one offline player landing on an island where the camp rolls
- **WHEN** the island's people are stood
- **THEN** the talker stands on the sand with one or two mates and their pile, and can be talked to and traded with

#### Scenario: The village always has them
- **GIVEN** a run whose coast cay is the fishing village
- **WHEN** the party lands there
- **THEN** the camp stands whatever its roll

#### Scenario: No camp on the first or the last island
- **GIVEN** any run seed
- **WHEN** the party stands on island 1 or the last one
- **THEN** no camp stands there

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

### Requirement: Helping the other balseros
Their favour SHALL ask for 2 rope to lash their raft and pay an inner tube and 10 Ánimo to the player who hands them over, once a run. Done, their prices drop to a friend's.

#### Scenario: Solo gives the rope
- **GIVEN** one offline player who has met them and carries 2 rope
- **WHEN** the player talks to them again
- **THEN** the rope goes, the player has an inner tube and 10 more Ánimo, and the favour is done for the run

### Requirement: Robbing the other balseros
A 2 s hold on the pile SHALL give the robber everything in it (what does not fit lies at the pile), take 20 Ánimo from every living player on the island and set the run flag `balseros_robados`. The pile holds the starting goods less what the party bought plus what the mates brought. From then on the group SHALL NOT trade, ask or take a favour, or chat; its talk says it remembers. On a later island it keeps no pile in sight and calls the party thieves when it sees them.

#### Scenario: Solo robs them
- **GIVEN** one offline player beside the untouched pile
- **WHEN** the player holds *Robarles* for 2 s
- **THEN** the player has the 2 inner tubes, 2 coconuts and 2 driftwood, has lost 20 Ánimo, and the pile is gone

#### Scenario: What was bought is not robbed twice
- **GIVEN** one offline player who bought one of the two inner tubes
- **WHEN** the player robs the pile
- **THEN** it gives one inner tube

#### Scenario: They remember on the next island
- **GIVEN** one offline player who robbed them on one island
- **WHEN** the player meets them on a later one
- **THEN** there is no pile, they call the player a thief, and a talk opens no trade

### Requirement: The other raft
On islands 2 to 5, never the last, at most once a run and on 20% of them by the set piece `other_raft`'s own dice, three balseros SHALL stand by the first palm beside their broken raft and two spare inner tubes. They SHALL NOT trade. While a visible player is within 7 tiles and their motor is dead, they SHALL argue, each line said by the next of them and heard by every peer who is not in a talk: an answer as soon as its question can have been read, the next question 7 s after that, and a rest of 50 s once a round of it is over. The argument SHALL NOT begin before their hail has been on the screen for as long as it takes to read. While a squad of the guard is out on the island (rowing in, ashore or rowing back) they SHALL NOT argue: with a visible player near they say one line as they learn of it (`call_squad`) and one once the squad is gone (`call_squad_gone`), each at most once a landing, in three ways; with nobody near they say nothing.

#### Scenario: A lone player walks up to the argument
- **GIVEN** one offline player landing where the set piece stands
- **WHEN** they come within 7 tiles
- **THEN** the three call out their lines in turn

#### Scenario: A lone player hears the hail first
- **GIVEN** one offline player who comes within their sight for the first time
- **WHEN** they call out to them
- **THEN** no line of the argument is said until the hail has been read

#### Scenario: Solo, the guard lands
- **GIVEN** one offline player beside them while they argue
- **WHEN** a squad rows in, walks the island and goes back aboard
- **THEN** they say one line as it lands, nothing while it is ashore, one line once it is gone, and then the argument goes on

### Requirement: Starting their motor
Their favour SHALL be paid by a player talking to them again with a Mecánico or Papo in the party, or with four nails, which are taken only when there is neither. The Mecánico MAY be any player of the party on their feet, not only the one who talks; one who is down or dead does not count. As they ask for it, the nails the island and the party are short of four SHALL be laid on dry ground within 12 tiles of them (`only_short`, "What a favour lays"), and their ask SHALL say that nails turn up about there. It SHALL give that player the two tubes and 10 Ánimo, mend their raft, end the argument and put them in the credits of every ending with an arrival.

#### Scenario: A lone player with four nails
- **GIVEN** one offline player who is no Mecánico and carries four nails
- **WHEN** they talk to them again
- **THEN** the nails go, they have two tubes and 10 more Ánimo, and the raft is whole

#### Scenario: A lone Mecánico
- **GIVEN** one offline Mecánico
- **WHEN** they talk to them again
- **THEN** the motor starts and no nail is taken

#### Scenario: A lone player on an island with no nails
- **GIVEN** one offline player who is no Mecánico, with empty hands, on an island with no nails where the crew stand
- **WHEN** the crew ask for a mechanic or four nails
- **THEN** four nails lie within a walk of the crew, and handing them over starts the motor

#### Scenario: A lone Mecánico finds no gift
- **GIVEN** one offline Mecánico on an island with no nails
- **WHEN** the crew ask
- **THEN** no nail is laid

#### Scenario: A Mecánico beside the one who talks
- **GIVEN** a party of two on that island, the host with four nails and no trade of motors, the client a Mecánico
- **WHEN** the host talks to them again
- **THEN** the motor starts and the host keeps the four nails

### Requirement: Robbing the other raft
Their tubes SHALL be robbed as any balseros' pile: a 2 s hold gives both, every living player on the island loses 20 Ánimo, and their favour closes. It SHALL NOT turn the other balseros' camp against the party.

#### Scenario: A lone player takes the tubes
- **GIVEN** one offline player beside the pile
- **WHEN** the hold completes
- **THEN** they have two tubes, have lost 20 Ánimo, and four nails no longer buy anything there

### Requirement: Caridad's list
*La lista de Caridad* SHALL be a found text of four handwritten pages, read in order from the inventory like the others: the raft she missed in 1991, the rafts of August 1994, the names on the wall, and a last page that says the lamp in the tower takes one jug and that Octavio's letter is there. She writes standard Spanish without the spoken contractions. Each page fits the sign-note card in both languages. Solo: the lone player reads it alone.

#### Scenario: Solo reads it
- **GIVEN** one offline player carrying the list
- **WHEN** they read it
- **THEN** its four pages open in order and the list stays in the bag

### Requirement: Alfredo at the dark house
Where Alfredo stands at the keeper's house of the dark lighthouse, his greeting SHALL say what he found there: he came too late, he buried her, and she left her list and a letter for a man whose funeral he went to. He then joins as he does elsewhere. On any other island his greeting is unchanged. Solo: one player hears it.

#### Scenario: Solo hears it
- **GIVEN** a 1-player run, offline, on the dark lighthouse, Alfredo not met before
- **WHEN** the player talks to him
- **THEN** he greets with the dark house's lines

### Requirement: The found letter and the captain
When Caridad's letter decides a capture and it was found (`caridad_carta_hallada`), the carrier SHALL answer Rodríguez that the house was dark and the letter was waiting there, in place of saying she gave it, and he takes off his cap before he lets the party go. The favour is otherwise the same: once a run, everything kept. Solo: the lone player answers.

#### Scenario: Solo, the found letter
- **GIVEN** a solo player with no background carrying the letter found on the dark lighthouse, captured for the first time
- **WHEN** the scene plays
- **THEN** after his question the player says the house was dark, he takes off his cap, and he lets the player go on

#### Scenario: The given letter
- **GIVEN** a solo player carrying the letter Caridad gave
- **WHEN** the scene plays
- **THEN** the player answers that she gave it, as before

### Requirement: The American capture
A whole party the American cutter takes SHALL play `beat_captura_us` instead of `la_captura`: Lieutenant Delgado gives water and food, reads the rule and hands the party to Rodríguez. Its outcome SHALL raise every player's thirst and hunger meters, set `captura_previa`, take no fire source and land the party on the island before. No plea is offered. The next capture is Rodríguez's own again.

#### Scenario: Solo, taken and fed
- **GIVEN** one offline player with thirst and hunger at 20, rammed by the American cutter
- **WHEN** the scene ends
- **THEN** both meters are at least 45 and they stand on the island before

#### Scenario: The car
- **GIVEN** a party taken with the almendrón aboard
- **WHEN** the outcome plays
- **THEN** the lieutenant says it was sunk, and `almendron_hundido` is set

### Requirement: Las cartas de la Yuma
*Las cartas de la Yuma* SHALL be a handwritten found text of five pages read all in order: four letters from Oda in Hialeah to her brother Nano (January, May, August, November) and the one he wrote on the back and never sent. First names only, nobody real, Spanish first; each page SHALL fit the note card in both languages. Only the drowned man has them. The same with one player offline.

#### Scenario: A lone player reads them
- **GIVEN** one offline player at 42 Ánimo with the letters in their bag
- **WHEN** they read them twice
- **THEN** the five pages open in order each time, they still have the letters, and they are at 52 Ánimo

### Requirement: Yusnavy at the bird colony
Yusnavy SHALL also stand on the rocky key when the party lands there before he has stood anywhere else that run and while fewer than three companions have stood: on the free rock or cliff cell nearest the bird colony that a player can walk to, or near the landing on the quarry look, which has no colony. Where the companion lot places him is unchanged. Solo: one player meets him and he joins.

#### Scenario: Solo, by the colony
- **GIVEN** one offline player in a run whose companion lot did not pick Yusnavy
- **WHEN** the party lands on the rocky key as island 4
- **THEN** Yusnavy stands on rock or cliff by the colony, and a talk has him join

#### Scenario: Met on the reef first
- **GIVEN** a run in which he stood on an earlier island
- **WHEN** the party lands on the rocky key
- **THEN** he does not stand there

### Requirement: Tomás by the hull
El Viejo Tomás SHALL also stand beside the freighter's hull on the shipwreck reef when the party lands there before he has stood anywhere else that run and while fewer than three companions have stood. There his greeting SHALL open with a line about the ship; anywhere else it plays as before. Where the companion lot places him is unchanged. Solo: one player meets him and he joins.

#### Scenario: Solo, by the hull
- **GIVEN** one offline player in a run whose companion lot did not pick Tomás
- **WHEN** the party lands on the shipwreck reef as island 5
- **THEN** he stands beside the hull, his greeting opens with the ship, and a talk has him join

#### Scenario: Three companions already
- **GIVEN** a run in which three companions have stood
- **WHEN** the party lands on the shipwreck reef
- **THEN** he does not stand there

### Requirement: A rolled chance
An NPC spawn rule marked `rolled` SHALL place its NPC only when a draw from the run seed, the NPC's id and the island's number falls under the rule's `chance`; the same run and island always give the same answer. A rule not marked places whenever it matches. Solo: the same.

#### Scenario: Half the runs
- **GIVEN** the rule of *La señora del cayo* with chance 0.5
- **WHEN** 400 run seeds are asked, each twice
- **THEN** about half place her, and each seed answers the same both times

### Requirement: La señora del cayo
On half the runs she SHALL stand by a palm on island 1. Her talk SHALL end with the stories the party has not told her yet, whichever way she greets (a stranger, somebody she knows from another run, or with news to give), of three: the barrio, why they leave, who stays. Telling one gives the teller one cup of rain water and her answer, and hides it for the whole party for the run. With all three told she only chats. With exactly 1 player, offline, that player may tell all three.

#### Scenario: Solo, three stories
- **GIVEN** one offline player at her palm
- **WHEN** they tell the three stories
- **THEN** they hold three cups of rain water, none can be told again, and her next talk offers none

#### Scenario: Solo, an old acquaintance
- **GIVEN** one offline player whom she has met in another run
- **WHEN** she greets them as somebody she knows
- **THEN** the greeting ends with the three stories, each for a cup

### Requirement: The people of the tour boat
On the mangrove key in its standard look, *Yamilé*, *Suset* and *El turista* SHALL stand near the sunk tour boat, on beach, hammock or the edge of the roots, each on their own cell; on the river mouth none does. Yamilé asks for one tarp and pays by showing the key (escape-routes "Someone who shows the ways out", ui-shell "Someone drew you the island"). The tourist asks for one coconut and pays every player of the session 12 Ánimo, once a run. Suset asks for nothing. Solo: the same favours with 1 player.

#### Scenario: Solo, one bar
- **GIVEN** one offline player who has met the tourist and carries two coconuts
- **WHEN** they talk to him twice
- **THEN** the first coconut buys 12 Ánimo and the second stays in the bag

#### Scenario: The river mouth
- **GIVEN** one offline player on the river mouth
- **WHEN** the island is loaded
- **THEN** none of the three stands on it

### Requirement: The last found texts
Four handwritten texts SHALL be found once a run each and read as every found text is: *La libreta de Ramón* beside his traps, the mangrove's old camp or the flotsam line, from island 3; *La lista* by the lighthouse tower; *El menú de la lancha* by the tour boat; and *La libreta de Yunior*, which he gives to the player who charges his phone. The list and the menu are read whole; the others one page a read. None SHALL lie on or next to a standing person's cell. Solo: the same with 1 player.

#### Scenario: Solo, the list
- **GIVEN** one offline player on the lighthouse key
- **WHEN** they pick up *La lista* by the tower and read it
- **THEN** its pages show in order and they gain 10 Ánimo, once a run

#### Scenario: Yunior's thanks
- **GIVEN** one offline player with Yunior along and a solar charger
- **WHEN** they give him the charger
- **THEN** his school notebook is in their bag, or at his feet when it does not fit

### Requirement: The smugglers
A standing NPC with a smugglers file SHALL be the crew of a go-fast boat. Whether they turn up SHALL be one roll from the run seed and their id at the file's chance; on a run where they do not, they are never stood. They stand on a beach of a far island and SHALL be shown, with their talk point, only in the file's ashore phases (night); in other phases every peer hides them. The first time they see a visible player within the file's sight (never a hidden player or one under water), or when a player talks to them first, the island's roll SHALL decide the deal or the robbery at the file's deal chance, except that a party with a living player of one of the file's deal backgrounds, or one of its deal companions joined, always gets the deal. They leave on every peer, with a notice, once they have been paid, have robbed or lost everyone they saw, or at dawn after being seen ("The smugglers wait for the answer" for whoever has just heard their offer), and are not stood on that island again that run. One offline player meets them exactly as four do.

#### Scenario: By day nobody stands there
- **GIVEN** one offline player on the island where the smugglers were stood, at midday
- **WHEN** the host steps them
- **THEN** their figure is hidden, their talk point is off and they have seen nobody

#### Scenario: A hidden player is never seen
- **GIVEN** the same player hidden 3 tiles from them at night
- **WHEN** the host steps them for 12 s
- **THEN** they are ashore and have still seen nobody, and at dawn nothing has been taken

#### Scenario: A Músico always gets the deal
- **GIVEN** a solo Músico seen by them on an island whose roll says robbery
- **WHEN** the host steps them
- **THEN** tonight is the deal

### Requirement: The smugglers' deal
On the deal they SHALL call it. A player carrying something who talks to them hears the offer and is then offered "Pagar el viaje"; their next talk pays: the host SHALL take every unit the player carries except keepsakes and secret things, set the run's tow flag and the dealt flag, and they shove off. The next crossing SHALL be towed by the boatman's tow rule with the smugglers file's cut, once. A player carrying nothing hears that they have nothing to pay with and is offered no payment.

#### Scenario: Solo pays for the ride
- **GIVEN** one offline player carrying 3 coconuts, 2 ropes and a keepsake, who has heard the offer
- **WHEN** they hold interact on them again
- **THEN** the coconuts and ropes are gone, the keepsake stays, the tow flag is set and the smugglers leave

#### Scenario: The ride cuts the next crossing
- **GIVEN** the tow flag set by the smugglers
- **WHEN** the next crossing's plan is made
- **THEN** its length is cut by the smugglers' share and the flag is spent

### Requirement: The smugglers' robbery
On the robbery they SHALL call it and mark every player they saw for the file's robbery time. When a mark runs out and that player is still within the file's run reach, the host SHALL take every unit the player carries except keepsakes and secret things. A player beyond the run reach before then keeps everything and the mark ends. Once no mark is left they shove off. They SHALL say that they robbed somebody, and the run SHALL remember it, only when they took something; from a player with nothing on them but keepsakes they leave with a line of their own that says there was nothing (`call_robbed_empty`). Nobody is hurt; talking to them does not stop it.

#### Scenario: Solo is robbed
- **GIVEN** one offline player 3 tiles from them carrying 3 coconuts, 2 ropes and a keepsake, on a robbery night
- **WHEN** the robbery time passes with the player still there
- **THEN** 5 units are gone, the keepsake stays, the player is alive and the smugglers leave

#### Scenario: Solo runs and keeps it all
- **GIVEN** the same player, marked
- **WHEN** they get beyond 8 tiles before the robbery falls
- **THEN** they keep everything, nothing is robbed and the smugglers leave

#### Scenario: Solo with nothing to take
- **GIVEN** one offline player, marked, carrying a keepsake and nothing else
- **WHEN** the robbery time passes with the player still there
- **THEN** the smugglers say that there was nothing and leave, and nobody speaks of a robbery later in the run

### Requirement: The bottle of notes
*Una botella con papeles* (`bottle_note`) SHALL be a handwritten found text of four papers read one at a time, the next unread each read, going on from run to run ("Found texts"), and the one read longest ago once all were read: a joke about the ninety miles, a cousin the current carried past Florida to Carolina, a packing list for the raft and a curse at the current (with a clean version for "Sin malas palabras"). The papers name no one and give no year, and each fits the sign-note card in both languages. One bottle lies beside the flotsam line of the first generated island the party reaches, once a run. The same with one player offline.

#### Scenario: Paper after paper
- **GIVEN** one offline player at morale 40 who never read a bottle, on the first generated island of a run, beside its flotsam line
- **WHEN** they pick up the bottle and read it twice
- **THEN** the first read opens the ninety-miles paper, the second the Carolina paper, and their morale is 50

#### Scenario: One bottle a run
- **GIVEN** a run that found the bottle beside the flotsam line on island 3
- **WHEN** the party lands on another island with a flotsam line
- **THEN** no bottle lies beside it

#### Scenario: Clean words
- **GIVEN** one offline player with "Sin malas palabras" on
- **WHEN** they read the paper that curses the current
- **THEN** the card shows its clean version, with no swearing

### Requirement: Una persona es una persona
Solo is a first-class mode, so the game's Spanish SHALL speak to the player as one person: *tú*, and Caridad's *usted*. This covers what the people of the cays and the companions say, the HUD's notices, the crossing's lines and every description. A line SHALL say *ustedes* only in a variant for a party of two or more (`PLAYERS_AT_LEAST`), when it truly speaks to several (El Chino signing off to his listeners, a balsero shouting to his own people), or when it is official (a loudhailer, a radio station). In co-op each player reads or hears the line as said to them, so the same words serve one player and four. With exactly 1 player, offline, no line speaks to a crowd.

#### Scenario: Solo, what a lone player hears
- **GIVEN** every line of every talk, less those in a state or a line for a party of two or more
- **WHEN** they are read in Spanish, the clean variants included
- **THEN** none says *ustedes* or gives an order to several, except the lines that do speak to several

#### Scenario: Solo, the notices
- **GIVEN** one offline player who sees the drone, ties the family's boat and gets a reading from the GPS
- **WHEN** each notice shows
- **THEN** it asks "¿Lo saludas o te escondes?", says "el dueño te saca de aquí" and "ya sabes dónde 'tás"

#### Scenario: Caridad, one teacher to another
- **GIVEN** one offline player whose background is *Maestro*, alone, holding the two drums
- **WHEN** they hand them to Caridad
- **THEN** she gives the medal "de colega a colega", and speaks of nobody else's teacher

### Requirement: Out of the hurricane's sea
On an island where a hurricane comes, nobody SHALL be placed on ground its sea will cover: no standing NPC, nor a balseros camp's mates, pile or raft. From the warning until it passes, a camp that sees a player calls the storm out instead of its hail, *los otros balseros* and *los del motor* greet and chat about it (before, during and after), and no mate walks out while it blows. Other islands place their people as before. The same for one offline player as for four.

#### Scenario: Solo is warned by the camp
- **GIVEN** one offline player landing on the storm cay with a camp on it
- **WHEN** the camp first sees them
- **THEN** it calls "¡Eh, familia! ¡Hay ciclón! ¡Busca techo!", and everybody and everything of it stands above the third step of the sea

#### Scenario: Nobody goes for coconuts in it
- **GIVEN** the hurricane blowing by day
- **WHEN** a mate's next trip is due
- **THEN** nobody walks out until it has passed

### Requirement: Taking a companion along
A companion who joins on a talk SHALL join only when a player says so. The first talk plays the greeting and the `join` lines, which say what they do and what they ask, and ends with two choices: "Vente conmigo" ("Come with me") and "Todavía no" ("Not yet"). The first makes the host bring them into the party from where they stand; the second, or leaving the question unanswered, changes nothing: they stay standing. Each later talk of a player who has heard the deal SHALL play one `join_again` line with the same two choices. One who was never taken along never joined: going on without them is no loss, costs no Ánimo and is not in the ending. A `join` state with no choices joins as its lines are said. A companion who joins by a meal or by a favour keeps that rule. In a party anyone may say yes, and an answer after they joined does nothing. With exactly 1 player, offline, the one player answers.

#### Scenario: Solo, not yet
- **GIVEN** one offline player who has just heard El Chino's deal
- **WHEN** they pick "Todavía no", or walk away from the question
- **THEN** he stays where he stands and nobody has joined

#### Scenario: Solo, asked again
- **GIVEN** that player
- **WHEN** they talk to him again and pick "Vente conmigo"
- **THEN** he said one short line, his standing figure goes and he walks after them

#### Scenario: Going on without him
- **GIVEN** one offline player who never said yes
- **WHEN** they leave the island
- **THEN** no companion was lost and no left-behind flag is set

#### Scenario: Two answers
- **GIVEN** a host and a client who both have the question open (with 1 player there is one answer)
- **WHEN** both pick "Vente conmigo"
- **THEN** the companion joins once

### Requirement: Camps keep apart
A spawn rule MAY keep its NPC a number of tiles from everybody else who stands on the island (`apart_tiles`). The host SHALL stand such NPCs after all the others, each on the free cell nearest its place that is at least that far from everyone already stood, or, where the island has none, on the nearest free cell. The other balseros and the crew with the motor SHALL keep 12 tiles, Garrido 3. Yoyo SHALL wait on the fourth island's reef. The same with exactly 1 player, offline.

#### Scenario: Solo meets both crews
- **GIVEN** one offline player on a reef where both crews camp
- **WHEN** the island's people are stood
- **THEN** the two talkers are 12 tiles apart or more, and neither is within 12 tiles of anybody else

#### Scenario: A small island still has its camp
- **GIVEN** an island with no free sand 12 tiles from its people
- **WHEN** a crew camps there
- **THEN** it stands on the free sand nearest its palm

### Requirement: Reírse de to'
What the people of the cays, the companions, the libreta, the rites and the endings say SHALL be fun to read more often than it is sad: people laugh at their own troubles, at the system, and with the quirks of whoever they miss. A line that tells of a death, a loss or a missing person SHALL keep its fact and SHALL end on a laugh or on going on, not on silence. No line SHALL laugh at a death itself, or be cruel to a teammate, and no line SHALL give a count of the dead. Quiet warmth is allowed, and so is the dry Spanish of officials. The same words serve one player and four: with exactly 1 player, offline, the lone player reads no other tone.

#### Scenario: Solo, a line that speaks of a death
- **GIVEN** every line a lone player can hear in every talk, rite and ending
- **WHEN** they are searched for the words of death and weeping
- **THEN** each line found is listed with the laugh or the way on it carries, and a new one that is not listed fails the check

#### Scenario: Solo, beside a wrecked raft
- **GIVEN** one offline player beside the empty life vest of a wrecked raft
- **WHEN** they hold the rite there
- **THEN** the line their libreta gains tells the goodbye and has a laugh in it

#### Scenario: Marisol's husband
- **GIVEN** one offline player who meets Marisol under the palm
- **WHEN** she tells of the raft that flipped
- **THEN** she says she has not seen her husband since and that he must be looking for parking, and nobody in the game says he drowned

### Requirement: Nobody starts over
The profile SHALL keep the ids of the last 1000 lines that its player read in earlier runs, said to them by people and companions, by themselves or by a teammate, each once, the last read at the end. A run counts for this however it ended: finished, given up, left by a guest, or kept and then replaced by a new one. They SHALL reach the host with the player's keepsakes, bounded there and taken once a run, and each player SHALL be talked to by their own past. A state whose pick is `CYCLE` SHALL give a player first the lines they have not heard in the runs before, in file order, and then the ones heard longest ago; a player with nothing behind them hears the list in file order. Among the entries of one state that hold with the same priority and the same conditions, the one whose first line the player has not heard, or heard longest ago, SHALL play. Priority and conditions SHALL decide first: a line that answers this run is never held back because it was heard. It chooses words only. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the next run
- **GIVEN** a 1-player offline profile whose last run heard Ramón's first two `chat` lines
- **WHEN** the next run's player chats with him
- **THEN** he says the third

#### Scenario: Solo, all heard
- **GIVEN** a lone player who has heard every line of a rotating list in earlier runs
- **WHEN** they chat
- **THEN** the line heard longest ago plays

#### Scenario: What happened this run
- **GIVEN** a lone player who has heard Ramón's greeting about the photo in an earlier run
- **WHEN** they meet him with the photo in hand
- **THEN** he speaks of the photo

#### Scenario: A party with one veteran
- **GIVEN** a client who heard Ramón's first two `chat` lines in an earlier run and a host who never met him
- **WHEN** each chats with him
- **THEN** the client hears the third line and the host the first

#### Scenario: Solo, a run given up
- **GIVEN** a 1-player offline profile whose player heard Ramón's first `chat` line and then gave the run up
- **WHEN** the next run's player chats with him
- **THEN** he says the second

### Requirement: Word gets round
A person's `DialogueData` MAY hold a state `noticias`: lines whose `slot` names a topic and whose conditions say when it holds. The ten companions SHALL each have a line for a player who lies dead, a companion dead, a player who came back, a squall, fog, a heat wave, a raft broken in the crossing just ended, a companion left behind, a capture, a robbery by the smugglers, the hurricane gone, the hurricane coming and the hurricane blowing, the mangrove, the lighthouse key while its lamp is out, the rocky key, the shipwreck key and the last island; the people who stand on an island have a line for what they could know. The host SHALL keep the run flags `alguien_murio` (a player lies dead), `alguien_volvio` (one who died has come back), `murio_un_companero`, `se_quedo_un_companero` and `se_partio_la_balsa` (until the next landing), the last one also when the landing took the raft apart.

Each person SHALL tell each player a topic at most once a run, the first in file order that holds and was not told ("Now before then"), and what was told SHALL come back with a saved run. In a talk it SHALL take the place of an unconditioned `chat` line, go before a price or warning of the person's own trade, or follow the greeting of somebody the person knows from another run. It SHALL never be put in a stranger's introduction, a favour's offer or thanks, or a `chat` line with conditions of its own.

Ashore, the host SHALL let one companion at a time say its news over its head in a call window, the one who has spoken least this run first, when a player it has that news for is within 7 tiles. Everybody on the island reads the window, so everybody on the island has then been told. A topic SHALL be called out by one companion only on each island: the others have theirs on the next island, or in a talk. The first comes no sooner than 10 s after landing, then no sooner than 100 s apart, and no sooner than 60 s after a player or a companion is lost: each loss counts, a second one or somebody who came back and died again like the first, and one on the crossing counts from the landing. While every living player ashore is asleep none of these times SHALL run and nobody SHALL speak up; a player asleep while another is awake has not been told. A companion who is frightened, hiding, in the water or dead SHALL say nothing, and nobody SHALL speak up while the hurricane blows.

No line SHALL say how anybody died or laugh at a death ("Reírse de to'"). It chooses words only: no meter, price, route or creature changes. Solo: the same with exactly 1 player, offline; the topics of a dead or returned player hold only in a party.

#### Scenario: Solo, after a capture
- **GIVEN** a 1-player offline run in which the coast guard has written the player up and let them go on, and Mirta already met
- **WHEN** the player talks to her twice
- **THEN** the first talk brings up the planilla in the place of the small talk, and the second is small talk again

#### Scenario: Solo, a stranger
- **GIVEN** a lone player with a capture behind them who has never met Mirta in any run
- **WHEN** they talk to her
- **THEN** she introduces herself and offers her trade, with no news in it

#### Scenario: Solo, nobody pressed a button
- **GIVEN** a lone player ashore with El Chino beside them while a squall falls
- **WHEN** ten seconds have gone by
- **THEN** he says his line about the rain over his head, and does not say it again when the player talks to him

#### Scenario: Quiet when it counts
- **GIVEN** a lone player with two companions while the hurricane blows, or half a minute after one of three was lost
- **WHEN** time goes by
- **THEN** no companion speaks up

#### Scenario: A friend died
- **GIVEN** two players with Papo along, one of whom has died on this island
- **WHEN** a minute has gone by and the living player stands near Papo
- **THEN** Papo says he kept the friend's drink for them, once

#### Scenario: Solo, somebody drowned on the way
- **GIVEN** a lone player who lands without one of their companions, whom the sea took, and with another who has news
- **WHEN** ten seconds have gone by
- **THEN** nobody has said a word; a minute after the landing the other speaks of who is missing, and no two companions joke on that island

#### Scenario: Two players, one telling
- **GIVEN** two players on the island, one beside Papo and one far off, while Papo has news of the coast guard
- **WHEN** he says it over his head and then the second player walks up to him
- **THEN** he does not say it again

#### Scenario: Solo, one voice a thing
- **GIVEN** a lone player with Papo and El Chino beside them, who has driven El Tigre off
- **WHEN** Papo has said his line about it over his head
- **THEN** El Chino does not call out his on this island; he says it when the player talks to him, or over his head on the next one

#### Scenario: Solo, a loss before going to sleep
- **GIVEN** a lone player with two companions, one of whom has just died, who lies down and sleeps till morning
- **WHEN** they wake up
- **THEN** nobody has spoken of it yet; a minute later the other companion does

### Requirement: The same favour in other words
The favours of Ramón (the trap, also while the inspector watches, and the seat in his boat), the other rafters (the rope), the couple with the motor, Yamile (the tarp), the tourist (the coconut) and Caridad (the kerosene) SHALL each be asked in at least two ways: entries of the same state with the same priority, conditions and answers, of which a player hears the one they have not heard in an earlier run ("Nobody starts over"). Every way SHALL by itself say what is needed, how many, and what the player gets for it. It chooses words only: need, price and reward come from the favour's data. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, asked again in the next run
- **GIVEN** a 1-player offline profile that heard Yamile ask for the tarp in its last run
- **WHEN** the next run's player meets her
- **THEN** she asks in other words, and still says that she needs a tarp and will show the way through the mangrove

#### Scenario: Solo, the first time
- **GIVEN** a lone player with no runs behind them
- **WHEN** they hear any of these favours
- **THEN** it is asked in the first way written in the file

### Requirement: Two companions talk
Every pair of companions SHALL have one exchange: a state `con_<other>` in the talk of one of the two, with a line of its own and the other's answer, in Spanish and English, each fitting a call window. Ashore, when no companion has news to tell ("Word gets round"), the host SHALL let two companions who stand within 8 tiles of each other, one of them within 7 tiles of a player who has not heard their exchange in an earlier run, have it: the opening line over the opener's head and, once it can be read (15 characters a second, at least 2.5 s), the answer over the other's. Among pairs who can, the companion who has spoken least this run opens. It shares the gap between two words of "Word gets round" (100 s).

An exchange SHALL be told at most once a run, and what was told SHALL come back with a saved run. No exchange SHALL start while the hurricane blows, nor on an island where a player or a companion was lost, or was lost on the way to it, until the next landing; a companion who is frightened, hiding, in the water or gone SHALL neither open nor answer. The lines a player hears count as heard ("Nobody starts over"). It chooses words only: no meter, price, route or creature changes. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, two companions together
- **GIVEN** a lone player ashore with Papo and El Chino beside them, no news to tell and no runs behind them
- **WHEN** ten seconds go by
- **THEN** El Chino asks Papo to fix his phone, over his own head, and a few seconds later Papo answers over his

#### Scenario: Solo, once
- **GIVEN** that exchange already told this run, or in an earlier run this player's profile still remembers
- **WHEN** the same two stand together near the player
- **THEN** they do not repeat it

#### Scenario: News comes first
- **GIVEN** a lone player with two companions just after a capture
- **WHEN** ten seconds go by
- **THEN** one of them speaks of the capture, and the exchange waits its turn

#### Scenario: Not over a loss
- **GIVEN** a party that has just lost a companion on this island
- **WHEN** the two who are left stand together
- **THEN** they have no exchange before the next island

### Requirement: The common news in two ways
In the state `noticias` ("Word gets round"), the topics that nearly every run has SHALL have at least two lines: for each of the ten companions the squall, the fog, the heat wave, the capture, the last island, the mangrove, the lighthouse key while its lamp is out, the rocky key and the shipwreck key; for everybody else, the ones among the squall, the fog, the heat wave and the capture that they speak of at all. The lines of one topic SHALL stand together in the file with conditions that hold at the same time, and of those that the person has told nobody in this run, while there is one ("Told once in each way"), the player SHALL hear the one they have not heard in an earlier run, or heard longest ago. A topic is still told once a run.

On the shipwreck key's yacht graveyard (`yates`) the ten companions SHALL speak of the yachts, and the lines about the freighter SHALL NOT be said there; both are the topic `naufragio`. It chooses words only. Solo: the same with exactly 1 player, offline.

The five traders SHALL each hold at least two lines for a gift, an offer worth too little, an offer they do not want and having nothing left, and at least three for a trade done, which take turns.

#### Scenario: Solo, fog in two runs
- **GIVEN** a 1-player offline profile that heard El Chino's line about the fog in its last run
- **WHEN** fog comes down in the next run and he speaks of it
- **THEN** he says his other line about the fog

#### Scenario: Solo, among the yachts
- **GIVEN** a lone player who has landed in the yacht graveyard with a companion
- **WHEN** the companion speaks of the place
- **THEN** it speaks of the yachts and never of a freighter

#### Scenario: Solo, two poor offers
- **GIVEN** one offline player who offers Fefa too little twice in a row
- **WHEN** she answers
- **THEN** each answer has other words, and both say that it is too little

### Requirement: The companions talk at sea
On a crossing with companions aboard an intact shared vessel, the host SHALL let one of them at a time say one line of the state `mar` of its talk, chosen by what the crossing is doing. Each line names its moment: `salida` (the first 20 s, from the third second; on the final crossing `estrecho` in its place while somebody aboard has a line of it), `tiburon`, `golpe` and `turbonada` (from 1.5 s to 12 s after a shark passed, after a rock or debris hit the vessel or a swell landed, and after a squall blew), `lancha` and `naufrago` (the same, after the cutter went away without them, and after a castaway was pulled aboard), `tierra` (the last fifth of the crossing) or `yuma` in its place on the final crossing, and `calma` (17 s with no line and no leak open; once, and a second time past the middle with two companions aboard). `calma` SHALL be true: never within 8 s of a danger that went by, dodged or not, of a bottle fished out or of an encounter taken or left behind, nor with a squall in sight (30 s) or rain coming down on them. What just happened goes first, then land, then setting off, then the calm. When a rider falls in while the vessel floats, one line of `borda` comes 1 s later, and when the vessel breaks one of `agua`; each comes at most once a crossing and waits for no quiet moment, and while the vessel stays broken nobody says anything else.

Every companion SHALL have at least four lines for `salida`, three for `tierra` and `lancha`, five for `calma`, two for `tiburon`, `golpe`, `turbonada`, `borda` and `agua`, and one for `yuma`, `estrecho` and `naufrago`, in Spanish and English, each in at most 2 rows of a call window. There are at least 11 s between two lines, at most 5 lines in a crossing and at most 3 from the same companion, which `borda` and `agua` do not count for and which hold back neither those two nor `tierra`, `yuma`, `lancha` and `naufrago`; the one who has said least goes first. A line SHALL be said at most once a run, which a saved run keeps, and of the lines left the one the crossing's first rider has not heard in an earlier run, or heard longest ago, comes first.

Nobody SHALL speak, `borda` and `agua` aside, while the crossing's HUD calls a danger or a cutter bears down, while its row is telling anything else but a job for free hands (its opening, how something ended; over the last tenth of the crossing only a danger holds them back), or while a rider is in the water. Nobody SHALL speak at all on a swimmers' or a board route, after a rider died on that crossing, or on the way out of an island where the party lost somebody. Only the riders of that crossing see a line, and it counts as heard for them ("Nobody starts over"). It chooses words only: no hazard, meter or route changes. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, setting off
- **GIVEN** a lone player who sails the raft with Papo aboard
- **WHEN** three seconds of a quiet crossing go by
- **THEN** Papo says a line about setting off, in a window by him, later one about the calm, and one when land shows

#### Scenario: Solo, Florida
- **GIVEN** a lone player on the final crossing with one companion, who has said all they may in a crossing
- **WHEN** Florida shows
- **THEN** the companion says their line for it

#### Scenario: Solo, the opening first
- **GIVEN** a lone player who sets off into the Gulf Stream with a companion
- **WHEN** the row says what the Stream does
- **THEN** the companion waits until it has been read, and then speaks

#### Scenario: Solo, one more aboard
- **GIVEN** a lone player at sea with El Chino
- **WHEN** they pull a castaway aboard
- **THEN** once the row has said who he is, El Chino says something to him, and nobody speaks of a quiet sea

#### Scenario: Solo, a shark goes by
- **GIVEN** a lone player at sea with Papo while the HUD calls a fin
- **WHEN** the shark passes
- **THEN** Papo says nothing until it has gone by, and then speaks of the shark

#### Scenario: Solo, not the same words
- **GIVEN** a lone player whose profile remembers one of Papo's lines about setting off
- **WHEN** they set off with Papo in a new run
- **THEN** he says another one, and none of his lines comes twice in that run

#### Scenario: The raft breaks
- **GIVEN** a lone player and a companion on a raft that breaks
- **WHEN** a second goes by in the water
- **THEN** the companion says one line about it, and then swims

#### Scenario: Solo, overboard
- **GIVEN** a lone player whom a swell throws off the raft, with Papo aboard
- **WHEN** a second goes by
- **THEN** Papo shouts at them once to climb back on, whatever else the crossing is calling

#### Scenario: Two riders
- **GIVEN** a host and a client who sail together with a companion, and a third player who stayed on the island
- **WHEN** the companion speaks
- **THEN** both riders read the same words by the companion, and the player on the island reads nothing

### Requirement: What the party did
In the state `noticias` ("Word gets round") each of the ten companions SHALL have a line for each of these, brought up by the run's flags once the party has done it: El Tigre driven off or killed; El Viejo driven off or killed; the guard's dinghy taken; the anchored patrol boat's stern robbed; a camp of other balseros robbed; the wedding on the beach stayed for; a favour done for somebody who is not a companion; the radio contest won; the American plane's drop; the bale taken aboard; the cooler adrift taken; the raft got out of the living room; the line at the well joined, cut or organized; a whole night of dominoes played; a fine from the inspector.

Each line SHALL be true however the thing ended, SHALL not say that the speaker was there (they may have joined later), and SHALL follow the rules of the Cuban voice and of "Reírse de to'". What the bale holds is never named. Words only: no meter, price, route or creature changes. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, El Tigre
- **GIVEN** a lone player with Papo beside them who has just driven El Tigre off
- **WHEN** the companions next speak up
- **THEN** Papo says over his head that the shark needs body work, once in the run

#### Scenario: Solo, the wedding
- **GIVEN** a lone player who stayed for the wedding, and El Chino, who joined on the next island
- **WHEN** the player talks to him
- **THEN** he says he is not in the pictures from that wedding, which is true

#### Scenario: Two players, one deed
- **GIVEN** a host and a client, and the client's player robbed the other balseros' camp
- **WHEN** a companion speaks up near either of them
- **THEN** both read the same line on their own screens

### Requirement: A shout in other words
Each thing the people ashore shout over their heads (the other balseros' camps, the smugglers, the fisheries inspector, the informer, the committee, the boatman) SHALL have at least two ways, and at least three when it can be heard in any run, each telling the player the same: who shouts, what they want, and what follows. Each peer SHALL show the way its own player has not read, in the file's order, and then the one read longest ago, as the profile keeps it; the host's message SHALL not say which. A shout in several lines SHALL go on in the way it started. A quarrel SHALL be one way of its own length, and once it is over the next one SHALL start. A shout called while a peer's player is away from the island shows no window there, and SHALL not count as read.

A companion's call whose lines take turns SHALL pick its line by the same rule. With no profile the plain words come, in the file's order. Words only: when they shout, how often and what they do next do not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the camp on another run
- **GIVEN** a lone player who read "¡Eh, familia! ¡Pa'cá, pa'cá!" on an earlier run
- **WHEN** a camp of the other balseros sees them again
- **THEN** it calls them over in other words

#### Scenario: Solo, the informer's two warnings
- **GIVEN** a lone player whose informer opened with the pencil he has sharpened
- **WHEN** the second warning comes
- **THEN** it is the one that belongs to it, and not the plain one

#### Scenario: Solo, waiting beside the motor
- **GIVEN** a lone player who stays beside the three with the washing-machine motor until they vote again
- **WHEN** they go on arguing
- **THEN** they quarrel about something else

#### Scenario: Two players, one camp
- **GIVEN** a host who has met the camp in three runs and a client in their first
- **WHEN** the camp hails them
- **THEN** each reads a way their own profile does not hold, and nothing about it is sent between them

#### Scenario: Solo, launched before the last warning
- **GIVEN** a lone player who puts to sea after the informer saw them, on their first run
- **WHEN** he shouts his warnings at an empty beach
- **THEN** the next run's informer still warns them in the plain words

### Requirement: Who lives in a house stands before it
When the host chooses the cell of a standing NPC, and when a role chooses a free cell for a box, a sign or a pick-up, the ground an island's building hides SHALL count as taken: the four rows behind each roof's back row and a cell past each of its sides. So a person placed at a house stands on its porch or beside it, where they can be seen and talked to. The cells are read from the island's layout alone, the same on every ask. Solo: the same rule with exactly 1 player.

#### Scenario: Caridad at home
- **GIVEN** one offline player on the lighthouse key
- **WHEN** the host stands Caridad at the keeper's house
- **THEN** she stands within 2 tiles of the house's cell and not behind its wall

#### Scenario: An island with no roof
- **GIVEN** a reef cay with no roofed cell
- **WHEN** the host stands somebody on it
- **THEN** they stand where they always did

### Requirement: Nobody follows the party to another island

An NPC placed on an island SHALL stand on that island only, known by its number and its layout together: the secret cay, which keeps the number of the island it was reached from, SHALL NOT stand that island's NPCs. This holds on every peer, for a player who joins later and for a run gone on with, and the same with one player offline.

#### Scenario: A lone player reaches the cay
- **GIVEN** one player offline on an island with NPCs
- **WHEN** they leave it for the secret cay
- **THEN** none of those NPCs stands on the cay

#### Scenario: A player joins on the cay
- **GIVEN** a host and a client on the secret cay
- **WHEN** another player joins
- **THEN** none of the three sees an NPC of the island left

### Requirement: A favour that would give nothing

The host SHALL refuse a favour whose only effect is to teach or lend a recipe the buyer already knows for good, before anything is taken and without using up its stock; the trader says so and the buyer's panel dims the row. The same with one player offline.

#### Scenario: The lashing is already known
- **GIVEN** a player, alone or with a team, who has learned `raft_amarre`
- **WHEN** they ask Tito for "Te tiro un cabo"
- **THEN** nothing leaves their hand, the one in stock is not sold, and Tito says they know it already

#### Scenario: The lashing is not known
- **GIVEN** a player who does not know `raft_amarre`
- **WHEN** they pay for "Te tiro un cabo"
- **THEN** they are lent it as before

### Requirement: A wary trader is told in words right for one and for many
The trade panel's line for a wary trader SHALL read right for one person and for a group ("Ramón: poca confianza, to' más caro", "Los balseros: poca confianza, to' más caro"; "Ramón: wary, costs more") and fit its row at both sizes of letters. Solo the same.

#### Scenario: Solo, a group that trades
- **GIVEN** exactly one player trading with a wary raft of balseros
- **WHEN** the panel shows
- **THEN** its second row reads "Los balseros: poca confianza, to' más caro"

### Requirement: A trader's answer ends before the pictures
The trader's answer in the trade panel SHALL wrap before the slots at the panel's right, in at most two rows, for every trader's every answer in Spanish and English and at both sizes of letters. Solo the same.

#### Scenario: Solo, refused
- **GIVEN** exactly one player who offers too little
- **WHEN** the trader answers
- **THEN** the whole answer is read and no word lies under the pictures

### Requirement: What a companion gives
Every companion SHALL give the party something a player can feel, held as data in its companion block, and the same with exactly one player:

- **Papo** aboard SHALL plug the shared deck's oldest open leak 4 s after it opens, with nobody pressing (each later one 4 s after he is done with the last), and the landing's wear on the raft SHALL be ×0.6 (crossing "Lashing wear on arrival"). He still builds and mends twice as fast.
- **Dayana** SHALL give 0.1 health a second to a living player who is up within her 6 tiles, and **Doctor Alfredo** 0.2; the best one near counts, on top of what the player mends by themself and at no cost in food. A resting player gains the night's rest instead, never both. They still heal the night's rest.
- **Ramón** SHALL bring a pescado salao or a coconut, **Yusnavy** a coconut, **Marisol** two, and **Yunior** a driftwood, a coconut, nails, a rag, a coconut or a rope, in turns ("What a companion brings").
- **El Chino**'s patrols that take longer to spot a player, **Tania**'s forecast of the boat and her second found page, **Yusnavy**'s stones and rope, **Tomás**'s routes and **Alfredo**'s plants SHALL stay as they are.

#### Scenario: Solo, Papo and the leak
- **GIVEN** one offline player on a raft with Papo aboard
- **WHEN** debris opens a leak and nobody touches it for 5 s
- **THEN** the leak is plugged

#### Scenario: Solo, a leak without him
- **GIVEN** the same crossing with Papo left ashore
- **WHEN** nobody touches the leak for 5 s
- **THEN** it is still open

#### Scenario: Solo, up beside the nurse
- **GIVEN** one offline player at 50 health, up, hungry, a tile from Dayana
- **WHEN** 20 s pass
- **THEN** they have gained 2 from her, and twenty tiles from her they would have gained nothing from her

### Requirement: What a companion brings
A companion whose block names things it brings SHALL, on the host, toss one of them (as many as its block says, one unless it does) to the nearest living player standing on dry ground within 4 tiles, 45 s after it stands on an island with its badge asking for nothing, or for nothing but a refill of a dry flask, and another each 180 s after that (Marisol 300 s), six an island at the most. The time SHALL not run while it asks for anything else (thirst, hunger, a cure, its health). Every peer SHALL see the thing fly from the companion's hand to the ground 12 px before the player's feet, on the companion's side (at their feet where that ground is water), where it is a pick-up like any other. The run's claims SHALL remember each one by the island's number and its turn, so an island begun again or a run gone on with gives none of them a second time. The things SHALL come in the block's order, beginning at the island's number. With exactly one player offline it works the same.

#### Scenario: Solo, one as an island begins and another on a long stay
- **GIVEN** one offline player with Yusnavy beside them, his flask full
- **WHEN** 45 s pass, and then 180 s more with him looked after
- **THEN** one coconut flies to the ground before the player's feet, then another, and never more than six on that island

#### Scenario: Solo, first things first
- **GIVEN** one offline player with a thirsty Yusnavy, his flask dry
- **WHEN** 50 s pass
- **THEN** he brings nothing, and once he has been given a drink he does

### Requirement: Taking one along does not cost the run
The run bot SHALL be able to travel with companions (`--companions=<id>[:<island>],...`), handing them drinks, food and cures out of its own bag as their badges ask, through the same path a player's hold takes. Over the same seeds, the careful player alone with any one companion from the first island SHALL win within 10 points of the same player with nobody.

#### Scenario: Papo along
- **GIVEN** the careful player alone (`--policies=attentive --sight=11 --party=1`) on seeds 1 to 40
- **WHEN** the table is run with nobody and with `--companions=papo`
- **THEN** the two win rates are within 10 points

### Requirement: A joke has one owner
A line that a person says SHALL be theirs: two people SHALL NOT end a line on the same four words, in Spanish or in English, unless the words are everyday ones (an order, a request, a year, a place) or belong to two crews of one trade; each exception is listed with its reason. A person MAY come back to a joke of their own.

A joke that `docs/JOKES.md` gives to somebody SHALL be told by nobody else, in a talk, a notice, a sign, an item, a libreta line or the player's own thoughts: whoever told it second SHALL have a line of their own, which still tells the player what the old one told them (an order such as "into the water", what a place or a sky does). For the jokes that have words of their own, a check SHALL look for them in every text of the game and name whoever says them besides the owner.

What a line says SHALL be true under the conditions it is said: nobody SHALL offer shade at a place that has none, and what a second capture in the same run says of the first SHALL NOT put days or weeks between them. A word a person uses to address others SHALL keep to that person's voice as `docs/CHARACTERS.md` gives it. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, two people end on the same words
- **GIVEN** every line a lone player can hear in every talk
- **WHEN** a new line of one person ends on the same four words as a line of another
- **THEN** the check names both, unless the words are listed with a reason

#### Scenario: Solo, caught twice in one run
- **GIVEN** a lone player caught for the second time in the same run
- **WHEN** Rodríguez opens the scene, in any of its ways
- **THEN** he speaks of the first capture as something of today

#### Scenario: Solo, the lady of the cay in the heat
- **GIVEN** a lone player who talks with the lady of the cay beside her palm, on a day of heat
- **WHEN** she says what to do about the sun
- **THEN** every way sends them under a roof, and none to the shade beside her

#### Scenario: Solo, a joke with an owner
- **GIVEN** a lone player, offline, whom Rodríguez may greet with "I know that face" and the patrol boat with a sea that is closed for inventory
- **WHEN** they come back to Ramón, to Gary and to Tania, and stand under a grey sky with the heat on them and no roof on the cay
- **THEN** each says something of their own, the player's own voice still sends them into the water, and no other text of the game says the words of those two jokes

### Requirement: Whoever talks is seen
The host SHALL stand a person, a camp's mates and its pile where no palm's drawing hides a quarter or more of a figure (the cell behind its foot and the crown over the four rows behind) and not right beside a fixed thing that answers the interact button: a palm, the workbench, the raft's site, the arrow post, the chest, a sign, drinking water, a set piece, the manual, the place of Ánimo or a page by a POI. The same island and run SHALL give the same cells. Exactly 1 player, offline, the same.

#### Scenario: Solo, the camp that calls you
- **GIVEN** one offline player on the coast cay's village, where the balseros camp by the last palm
- **WHEN** they walk up to the one who shouted, from any side
- **THEN** no palm hides the talker, the mates or the pile, none of them stands right beside the bench, a palm or the arrow post, and the button talks to them

#### Scenario: Solo, the page by the camp
- **GIVEN** one offline player on a reef where the balseros camp by the palm grove whose songbook lies there
- **WHEN** the camp is pitched
- **THEN** neither its pile nor a mate is on the songbook's cell

#### Scenario: Solo, the first person of the game
- **GIVEN** one offline player on the sandbar with la señora del cayo by her palm
- **WHEN** they look for her
- **THEN** she stands in plain sight within 5 tiles of that palm

### Requirement: How far a person steps aside
"Whoever talks is seen" SHALL choose among the cells a rule allows: its ground, its tiles apart and the cells closed to people come first. A person SHALL take the clear cell nearest their place when it is at most 4 tiles farther than the nearest cell of all; else, by the same measure, the nearest that no palm hides; else the nearest. A camp's mates and pile SHALL take theirs round the talker, within the camp, in the same order, and never on a page by a POI.

#### Scenario: Solo, nowhere else to stand
- **GIVEN** one offline player on an island where every cell within 4 tiles of a person's nearest is hidden by palms
- **WHEN** the host stands that person
- **THEN** they stand on the nearest cell, as before

#### Scenario: Solo, who hides still hides
- **GIVEN** one offline player on the coast cay where El Chino hides in the scrub
- **WHEN** the host stands him
- **THEN** he is on a scrub cell

### Requirement: What the seed lays does not follow the people
What is laid by dice that ask where the people are (the locked box and its clue, the slogans and their cache, a favour's things, the boatman's parts, the found pages) SHALL be drawn by the people's places, as if nobody had stepped aside from them. Only what somebody then stands on SHALL go to the nearest free cell. Exactly 1 player, offline, the same.

#### Scenario: Solo, the seed's box stays
- **GIVEN** one offline player on an island whose people stepped aside
- **WHEN** the locked box and its clue are laid
- **THEN** each lies where the same run seed laid it when nobody did, unless somebody stands there

### Requirement: The trade window says how to offer something else
Until the trader answers, the trade window SHALL say that the offer is what the player holds and which buttons change it, on the device in use, a touch screen included. When the player picks another slot, the trader's old answer SHALL go and the hint come back.

#### Scenario: Solo, an offer turned down
- **GIVEN** one offline player whose offer a trader refused
- **WHEN** they hold another thing
- **THEN** the refusal goes and the window says again how to change the offer

### Requirement: The box and the bale are talked about while they are true
A companion's word about the American plane's drop SHALL wait until its box is on the ground, and SHALL still be told on later islands. A companion's word about the bale SHALL be told only until its owners have come for it, for they never come back in that run.

#### Scenario: Solo, seen from the air
- **GIVEN** one offline player with a companion, seen by the plane on its first pass
- **WHEN** the plane has not dropped its box yet
- **THEN** the companion says nothing about food that came down
- **AND** once the box lies on the ground, they do

#### Scenario: The owners have been
- **GIVEN** a party that hauled the bale aboard, and its owners came and left
- **WHEN** a companion who had not spoken of it is talked to on the next island
- **THEN** they do not warn of somebody coming for the package

### Requirement: Tania's forecast knows the boats are in port
While the weather keeps the boat that goes round an island in port, wherever it was on its round, the forecast on a companion's badge SHALL say that it is in port, as "Tania reads the patrol's log" has it, and so SHALL a talk with no fresher news to tell (nothing of the boat while the hurricane blows). Neither SHALL tell of it as one that comes, nor give a time to its next pass. A boat docked with its squad ashore SHALL still count as here. Solo, offline, the same.

#### Scenario: Solo, a squall stops the boat halfway round
- **GIVEN** exactly one player, offline, with Tania on a cay whose boat is away on its lap
- **WHEN** a squall starts
- **THEN** her badge says "Lancha en puerto", and so does she once she has told the news of the squall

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

### Requirement: The speaker's picture talks
On the talk panel of a standing NPC, the speaker's portrait SHALL bob one whole pixel, six times a second, while the line is being written, rest for its next 6 letters after a comma or a full stop, and be still once the line is whole. The panel SHALL slide up 4 px into its place when a talk opens and leave downwards as a copy when it closes, both within 0.15 s; the talk opens, takes presses and closes in the frame it always did. The picture's place never moves. Solo and co-op are the same.

#### Scenario: Solo, a line is written and skipped
- **GIVEN** a solo player talking to an NPC with a portrait, a line half written
- **WHEN** they press to show it whole
- **THEN** the portrait was bobbing and is still in that frame

### Requirement: The player speaks for one
What the player's own body says ashore, in whatever file the line lives, their feats and whatever else they write in the libreta, and what a set piece tells of what they did SHALL speak for one person, in Spanish and in English, in one wording that is also true with friends beside: no "nosotros", "nos" or verb of several, no "we" or "us". Aboard a line may speak for the player and the raft. A line that does speak of two who are there (the raft and the writer, Dayana and the writer), or that uses such a word to oneself ("Vamos a ver"), is listed with its reason. El Recomendado's slogans speak as an official poster does, and there the "we" is the joke. With exactly 1 player, offline, no such line names a party that is not there.

#### Scenario: Solo brings down El Tigre
- **GIVEN** a 1-player run, offline, whose player has killed El Tigre
- **WHEN** the libreta writes the feat
- **THEN** it reads "Cayó el Tigre" and not "Matamos al Tigre", whichever of its ways is drawn

#### Scenario: Solo sees the norte start
- **GIVEN** a 1-player run, offline, on a reef whose norte reaches its first level
- **WHEN** the player says it
- **THEN** the line ends "Mientras más se espera, peor." ("The longer the wait, the worse.")

#### Scenario: Solo, the farewell of a friend
- **GIVEN** two players, one of them dead, and the other one alone at the rite on the shore
- **WHEN** their libreta writes it
- **THEN** it says what one person did: "Le hice su despedida en la orilla" ("I said my goodbye on the shore")

#### Scenario: Solo, tired to the bone
- **GIVEN** exactly 1 player, offline, in English, whose energy falls below 25
- **WHEN** they say each of the lines for it
- **THEN** none of them says "we"

### Requirement: A shout and the talk after it
What a person or a companion shouts over its head from a state of one way whose lines take turns SHALL count as heard by every player who is on the island to read it, by the same rule that picks the line on that player's screen ("A shout in other words"). A talk that plays that state after it SHALL give that player another line while there is one they have not heard this run, and then the one heard longest ago; so SHALL a talk after a talk. Nothing about it SHALL be sent, and it SHALL come back with a saved run. Words only. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, hungry and asked
- **GIVEN** one offline player beside Papo, who has just called out his first `hungry` line
- **WHEN** they talk to him
- **THEN** he says his second

#### Scenario: Out at sea
- **GIVEN** a lone player who has left the island
- **WHEN** somebody on it shouts
- **THEN** nothing counts as heard

### Requirement: A need told once
A talk with a companion in need SHALL give the lines of its most pressing need: a night's rest, a fire that is missing, food, water (before food once its flask is empty and it is as thirsty as its badge says), its pills. A need that companion told that player in a talk in the last 90 s SHALL be skipped, for its badge says it: the talk goes on to its next need, to its news or to small talk. When a loss holds for that player that the companion has not told them (a player dead, a companion dead, a player who came back, the raft broken, a companion left behind), its line SHALL come first and the need after it, in the same talk. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, a friend and an empty belly
- **GIVEN** one offline player with a hungry Papo, whose companion El Chino has died on this island
- **WHEN** they talk to Papo
- **THEN** he speaks of who is missing and then of his hunger, in one talk

#### Scenario: Solo, asked again at once
- **GIVEN** a lone player to whom Papo has just said that he is hungry, after a night in the coast guard's hands
- **WHEN** they talk to him twice more, and once more two minutes later
- **THEN** he speaks of the arrest, then makes small talk, and then says he is hungry in other words

### Requirement: Now before then
In the state `noticias` of every companion the topics SHALL stand in this order: the losses (`murio`, `companero_murio`, `volvio`, `rota`, `companero_quedo`), what is happening now (`huracan`, `cielo`, `turbonada`, `neblina`, `caloron`), and then everything else. Each companion SHALL have a line for the hurricane while it blows (`huracan`), said in a talk, and then its line for the sky before it SHALL NOT hold. Papo, who may be met for the first time in it, SHALL have a greeting for the hurricane that comes before every other of his, for a stranger and for a face he knows; to a stranger he SHALL also say his name and his trade in it. Words only. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, a favour can wait
- **GIVEN** a lone player who did a favour yesterday, with Marisol beside them while the hurricane blows
- **WHEN** they talk to her
- **THEN** she speaks of the hurricane

#### Scenario: Solo, first met in the hurricane
- **GIVEN** a lone player who has never talked to Papo
- **WHEN** they first talk to him with the hurricane on top of them
- **THEN** he tells them to hold on to the launch and who he is, and nothing more about the weather

#### Scenario: Solo, a known face in the hurricane
- **GIVEN** a lone player who has talked to Papo in five runs
- **WHEN** they first talk to him in this one with the hurricane on top of them
- **THEN** he tells them to hold on to the launch, and nothing more

### Requirement: Caught together
When a capture's outcome moves the party, each living companion taken along SHALL have the run flag `companion_<id>_caught`. A companion's lines about the capture SHALL be true of the one who says them: a line that only somebody who was elsewhere can say holds without that flag, and one that only somebody who was there can say holds with it, two ways at least for each case. So SHALL a line about a favour that says the companion heard of it from others: it does not hold for one who travels with the party. Words only. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, both in the boat
- **GIVEN** a lone player whom the coast guard took with El Chino beside them
- **WHEN** they talk to him
- **THEN** he complains of his own new file, and does not say that he heard about it

#### Scenario: Solo, he came later
- **GIVEN** a lone player caught before they met El Chino, who has joined since
- **WHEN** they talk to him
- **THEN** he speaks of it as somebody who heard

### Requirement: More to say on the trip
Each companion SHALL have, for as long as it travels with the party (the flag `companion_<id>_alive`), at least eight `chat` lines of its own for the trip, before the ones it has for anybody, taking turns with them. Nobody who has not joined, was left behind, stayed or died SHALL say one. Yunior SHALL keep, on the trip too, the chats that go with what became of his charger and of his uncle, and a chat that hints at a favour of his (his phone, his uncle's cap) SHALL be among the first five of its list, or he would never get to it. Words only. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, twelve talks
- **GIVEN** one offline player with Dayana in the party and nothing else to tell
- **WHEN** they talk to her twelve times
- **THEN** she says twelve different things, the eight of the trip first

#### Scenario: Solo, not yet
- **GIVEN** a lone player who has not asked Dayana along
- **WHEN** they talk to her
- **THEN** she says nothing about travelling with them

### Requirement: Nobody ashore tells the wrong hour
A line that somebody who stands on an island says to a player SHALL NOT name an hour, a sun or a rain that may not be there, unless its entry or the line itself has a condition on the hour or the weather. A line that only tells of a greeting is not one. El Loco SHALL open his first talk with a line of the squall while one blows and with one of the night by night, for a stranger, and with his usual one otherwise; for somebody he knows, his second line in a squall is about the leaks and not about the shade. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, two in the morning
- **GIVEN** one offline player who meets Eusebio, Garrido or la señora del cayo by night
- **WHEN** they greet the player
- **THEN** nobody says good morning or good day

#### Scenario: Solo, a squall at El Loco's
- **GIVEN** one offline player who has never met El Loco, in a squall
- **WHEN** they talk
- **THEN** what he takes for the forecast is thunder, and he offers a roof and not shade

### Requirement: Friends are hailed as friends
Once the favour of a balseros group is done in the run, by anybody of the party, the group SHALL hail the players it sees first on another island with a call of its own (`call_friends`, three ways), in place of the call for strangers; a group that was robbed still calls thieves, and with the sea shut by a hurricane they still call the storm. A player who talks to a group before it hailed anybody on that island SHALL count as hailed. Being given the rope SHALL have three ways to be thanked. Solo: the lone player's favour is the party's.

#### Scenario: Solo, the rope people again
- **GIVEN** one offline player who gave the rafters their rope
- **WHEN** they see the player on the next island
- **THEN** they hail them as the one with the rope and not as a stranger

#### Scenario: Solo, talked to first
- **GIVEN** one offline player who talks to the rafters before they saw them
- **WHEN** the group sees the player afterwards on that island
- **THEN** no hail follows

### Requirement: The smugglers tell the deal once
On the deal, the smugglers SHALL tell a player the whole of it (what they have, the price, the photo, how to accept) the first time in a run, and in two lines from then on, on whatever island; to whoever heard it in an earlier run, whichever of the two forms they heard longest ago. When the guard brought the party back to the island where they stand and the player had heard the deal before in that run, they SHALL say that they know it, and how to accept. Every form of the deal is the offer: the next talk pays. In a robbery, whoever talks to them SHALL hear one of three lines, which take turns over the run. The host remembers whom they told, also in a run left for later. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the second night
- **GIVEN** one offline player who heard the whole deal on one island and did not pay
- **WHEN** they talk to the smugglers on another one
- **THEN** they hear it in two lines, and their next talk pays

#### Scenario: Solo, back from the guard
- **GIVEN** one offline player who heard the deal, was caught and stands on the same island again
- **WHEN** they talk to the smugglers
- **THEN** they are asked whether they got caught, and the price is the same

#### Scenario: Solo, robbed twice
- **GIVEN** one offline player who is robbed on two islands of a run and talks to them both times
- **WHEN** they answer the second time
- **THEN** it is not the line of the first time

### Requirement: Ramón remembers where you met
A talk with a skipper by his own boat SHALL set the run flag `<his id>_junto_al_bote`. Ramón, greeting somewhere else a party that talked to him by his boat in that run, SHALL open with the three nails he had lost, and SHALL NOT give his name again; the photo of his son and the trip in his boat still go first. By his boat he SHALL NOT give his name to a player who met him in an earlier run, nor to one who met him elsewhere in this one (`<route>_greet_met`). With no guard post on that coast, his talk about the nails SHALL send the player to the three houses on the point. The trap mended by somebody who knew him from an earlier run SHALL have lines of its own, true too for whoever knows him and never mended it: they do not say that the player knows the knot or the salt already, and what the salt does is in them. The six people with a greeting for an old acquaintance (Ramón, Fefa, Tito, Caridad, Mirta, El Loco) SHALL use it from the fourth run in which a player meets them. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, from the cove to the reef
- **GIVEN** one offline player who talked to Ramón by his boat and left on their own raft
- **WHEN** they meet him by his traps on the next island
- **THEN** he says that the nails turned up, and does not introduce himself

#### Scenario: Solo, a face from another run at the cove
- **GIVEN** one offline player who met Ramón in an earlier run
- **WHEN** they talk to him first by his boat
- **THEN** he does not introduce himself

#### Scenario: Solo, the fourth meeting
- **GIVEN** one offline player who met Ramón in three earlier runs
- **WHEN** he greets them
- **THEN** it is the greeting for an old acquaintance

### Requirement: What goes on now comes first
Among the news Ramón has to tell as a companion, a loss (a death, a companion lost or left behind, somebody who came back, a raft broken) SHALL come first, then what goes on now (the hurricane that blows, the sky before one, the squall, the fog, the heat), and then everything that is over. While a hurricane blows he SHALL have a line about it. About a capture he was in himself he SHALL speak as one who was in it, and only somebody who was elsewhere asks how it was. His chat about the last stretch SHALL NOT be said before the last island. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, in a hurricane after a capture
- **GIVEN** one offline player with Ramón, caught on the island before, while a hurricane blows
- **WHEN** Ramón brings up some news
- **THEN** it is the hurricane

#### Scenario: Solo, caught together
- **GIVEN** one offline player and Ramón, released after a capture
- **WHEN** he speaks of it
- **THEN** he speaks of the form he got himself

#### Scenario: Solo, on the third island
- **GIVEN** one offline player with Ramón on the third island
- **WHEN** he has said all his chats
- **THEN** none of them was about the last stretch

### Requirement: The report says what was taken
When a capture sends the party back, Rodríguez's closing words SHALL say that the raft is confiscated with the means of ignition, in every way he has of saying it, and hold for a party that had no raft. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, caught with the raft built
- **GIVEN** one offline player with a finished raft on the beach
- **WHEN** the guards catch them and send them back
- **THEN** the report says the raft was taken, before they wake where there is none

### Requirement: Nobody calls a downpour calm
A companion aboard SHALL NOT say a line of the moment `calma` ("The companions talk at sea") while the weather falling on the party is rain, a storm's, a squall's or any other. Its turn is not lost: once the rain has stopped the calm is told as ever, if it is true then. Host only; nothing more is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, rain on a sea with nothing in it
- **GIVEN** one offline player and one companion on a raft crossing with no danger near and rain falling
- **WHEN** the seconds go by that would bring a line about the calm
- **THEN** nobody says one, and with a dry sky somebody does

### Requirement: The informer knows whom he has seen
On a day after the one on which an informer first noticed the party, he SHALL call them as people he knows (his `call_morning` ways, by turns, true at any hour) and not as strangers who have just landed. While a squall keeps the island's launch in port and none of its people are ashore, his grace, his warnings and his signals SHALL stand still, and once a day he SHALL call that to a party that has been in his sight for some seconds of it (`call_rain`), whether he has informed already or not. The grace and the signals of the committee's watch, which goes by the same clock, SHALL stand still too. It is kept with the run. Solo the same.

#### Scenario: Solo, a second day on his cay
- **GIVEN** exactly one player, offline, whom Eusebio noticed yesterday
- **WHEN** he sees them on the new day
- **THEN** he calls "¡Día nuevo, compañero, y yo empezando a ver clarito! ¿Y el detallito?" or its other way, and not that everybody who lands gets written down

#### Scenario: Solo, Eusebio in the rain
- **GIVEN** exactly one player, offline, noticed by Eusebio as a squall ties the launch up
- **WHEN** the squall lasts longer than his grace
- **THEN** he says once that the launch comes when it clears, warns of nothing, tells nobody, and his grace goes on in the calm

#### Scenario: Solo, Fefa's lamp in the rain
- **GIVEN** exactly one player, offline, standing in the light of the committee's porch at night during a squall that ties the launch up
- **WHEN** Fefa's grace would run out
- **THEN** she tells nobody until the squall is over

### Requirement: The inspector knows whom he has stopped
Inspector Garrido SHALL greet a player of a party he has already fined in this run, or from which somebody has run from him, as somebody he knows, in words true of whichever of them he speaks to: he says the rule again and what paying in advance is worth, and does not introduce himself as to a stranger. Without either, his first greeting is as it was. Which of the two it is comes from the run's own flags. The same with exactly 1 player, offline.

#### Scenario: Solo, fined and then a talk
- **GIVEN** exactly one player, offline, whom he fined for a lobster a minute ago
- **WHEN** they talk to him for the first time
- **THEN** he says that the fine has made the introductions, and repeats the rule

#### Scenario: Solo, a runaway
- **GIVEN** exactly one player, offline, who ran from him, so that he called the boat
- **WHEN** they talk to him
- **THEN** he says that a flight is on record and that the boat has been told

### Requirement: The smugglers wait for the answer
Smugglers whose offer a player has heard less than 45 s ago (the file's `offer_wait_s`) SHALL still be there at dawn, and SHALL leave once that time is up or once 45 s of the day have gone by, whoever asks them again meanwhile. Whoever says yes in that time is dealt with as at night. Solo the same.

#### Scenario: Solo, an offer at the last minute
- **GIVEN** exactly one player, offline, who hears the whole offer 2 s before dawn
- **WHEN** dawn breaks
- **THEN** they are still on the beach, a second talk pays them, and with no second talk they are gone within 45 s

### Requirement: The most heard lines take turns
What a companion says in almost every run SHALL have more than one way, and the least recently heard SHALL come first. Each of the ten companions SHALL have at least two ways of answering a bite that leaves it almost as hungry (`fed_poco`), three for Papo and Marisol; two whispers for the guard ashore (`guardia_en_tierra`); at sea two lines of the moment `turbonada` and three of `lancha`; and two lines about a favour the party did (`favor`) that hold while it travels with the party and that say what they speak of, for they may come half an hour after it. A line of `lancha` SHALL be true of the Cuban and of the American cutter, and whether it saw the raft or not; a whisper SHALL still ask for silence, for stillness or to get down. Dayana SHALL thank whoever bandages her in two ways, and Ramón SHALL ask for the nails of La Esperanza II in three, each asking for the same three nails and promising the same ride. Words only. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, three small bites
- **GIVEN** exactly one player, offline, with a hungry Papo beside them
- **WHEN** they hand him three bites, each of which leaves him almost as hungry
- **THEN** he answers in three ways

#### Scenario: Solo, the guard lands twice
- **GIVEN** exactly one player, offline, to whom Papo whispered while a squad was ashore
- **WHEN** another squad lands and they talk to him
- **THEN** he whispers something else

#### Scenario: Solo, a favour in two runs
- **GIVEN** exactly one player, offline, who did a favour in two runs with El Chino in the party
- **WHEN** they talk to him in the second one
- **THEN** he speaks of the favour in other words than in the first

### Requirement: The blue raft in his own words each time
Each of Ramón's greetings for a face he knows that ends on his son's blue raft SHALL end on words of its own, so that whoever meets him run after run is not asked with the same sentence. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, three runs in a row
- **GIVEN** exactly one player, offline, whom Ramón greets as an old friend, as somebody he met in another run, and as somebody he met by his boat
- **WHEN** they hear the three greetings
- **THEN** no two of them end on the same line

### Requirement: Rain is caught in a tarp
Nobody SHALL answer the rain by asking for jugs or bottles: only a rain catcher, which a tarp makes, fills in the rain. Whoever says what to do in a squall ashore SHALL name the tarp ("la lona"), in Spanish and in English. Words only. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, a squall with company
- **GIVEN** exactly one player, offline, with a companion on an island where a squall breaks
- **WHEN** they talk to them
- **THEN** what the companion asks for is the tarp, which catches rain, and not a jug, which does not

### Requirement: Met in the hurricane, he says his name
Papo, met by a player who has never talked to him in any run while the hurricane blows, SHALL tell them to hold on to the launch and, in the same talk, his name and his trade. A player who has met him before SHALL hear only the first. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, a stranger in the hurricane
- **GIVEN** exactly one player, offline, who has never talked to Papo
- **WHEN** they first talk to him with the hurricane on top of them
- **THEN** he says to hold on to the launch, and that he is Papo, a mechanic

### Requirement: The swim of the crew is not all she has to say
While a patrol boat lies at anchor with its crew in the water, a talk with Tania SHALL tell her news first; with none left she SHALL say a word about the boat, in one of at least three ways, and make small talk in the same talk. A boat in sight or about to be SHALL still come before both. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, a long afternoon at anchor
- **GIVEN** exactly one player, offline, with Tania, who has heard of a favour, and a patrol boat at anchor
- **WHEN** they talk to her four times
- **THEN** she tells of the favour, and then three times something of the boat, never in the same words, with small talk after it

### Requirement: A quarrel comes in rounds
The rafters' quarrel ashore SHALL be told in rounds, the lines of one entry of its state. A question SHALL be answered as soon as it can have been read (`CallWindows.show_s`, never under 3 s), the next exchange SHALL come `argue_every_s` (7 s) after an answer, and after the last word of a round they SHALL rest `argue_rest_s` (50 s), both data, or longer once every round was told ("A quarrel told whole is left for a good while"). They SHALL NOT go on, nor hail anybody, while the only player near who sees them has a talk open on the host's screen, and no peer SHALL be shown a line of it over a talk of their own. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, walking past
- **GIVEN** exactly one player, offline, who comes near while they are about to ask one another something
- **WHEN** the question is said and the player goes on walking
- **THEN** the answer comes about 3 s later

#### Scenario: Solo, building beside them
- **GIVEN** exactly one player, offline, who works beside their camp
- **WHEN** a round of the quarrel is over and another is still untold
- **THEN** nobody shouts for 50 s, and then another round begins

#### Scenario: Solo, in the middle of a talk
- **GIVEN** exactly one player, offline, who is talking to one of the three
- **WHEN** the time for the next line comes
- **THEN** nothing is shouted until the talk is closed

### Requirement: The smugglers begin with whoever has time
A crew of smugglers SHALL see nobody during the party's first seconds on an island (the file's `landing_s`, 6 s), so whoever lands at night reads where they are before anything is asked of them, and SHALL begin with nobody when less than the file's `dawn_s` (20 s) is left of their stay ashore: they put out unseen and may be met another night (whoever has heard their offer by then is waited for: "The smugglers wait for the answer"). A player who talks to them first SHALL still be answered. Solo the same.

#### Scenario: Solo, landing beside them
- **GIVEN** exactly one player, offline, who lands at night within sight of a crew on a robbery night
- **WHEN** 5 s pass
- **THEN** nobody has called and nothing is marked; a second later they call

#### Scenario: Solo, just before dawn
- **GIVEN** exactly one player, offline, who comes into their sight 10 s before dawn
- **WHEN** dawn breaks
- **THEN** they have hailed nobody, and no notice says that they left

### Requirement: A warning is for whoever is still there
The Comité's keeper SHALL call her warnings only to a player who stands in the post's light at that moment. For whoever has left it, the only thing said is that she let it go.

#### Scenario: Solo, out of the light in time
- **GIVEN** exactly one player, offline, seen in the light, who has been out of it for longer than the time to a warning
- **WHEN** she forgets them
- **THEN** the goat is the only line she has said since she saw them

### Requirement: Quiet while the guard is ashore
While a patrol boat has its people on the island, or rowing in or out, no companion SHALL call out news, an exchange, a pill or its hunger, and nobody ashore SHALL be shouted at by one. A hunger that came meanwhile SHALL be called out once the guard has gone, if it is still there. Whoever talks to a companion then SHALL hear, once a landing and before any news or small talk, one line of its state `guardia_en_tierra`, in Spanish and in English, that says to keep still; a companion who needs water, food or its pill says that first. Each of the ten companions SHALL have such a line. Solo the same.

#### Scenario: Solo, a squad on the beach
- **GIVEN** exactly one player, offline, with Papo beside them and news to tell, while a squad searches the island
- **WHEN** a minute passes, and then the player talks to him twice
- **THEN** he has called nothing out; the first talk is his line for the guard and the second is what he had to tell

#### Scenario: Solo, hungry at the wrong moment
- **GIVEN** exactly one player, offline, whose companion gets hungry while a squad is ashore
- **WHEN** the squad has rowed off
- **THEN** the companion calls out its hunger then, once

### Requirement: Whoever joins knows what they saw
From the moment a companion joins the party, the host SHALL take as hearsay every flag of the run that already held, and that companion SHALL NOT call such news out by itself: it tells them when somebody talks to it. The weather and the place are seen and not heard, and count as anybody's. For 20 s after somebody joined, and for 20 s after a person ashore was talked to, nobody SHALL call anything out. A companion that joins with the guard already ashore SHALL NOT take fright of that landing. What each took as hearsay SHALL come back with a saved run. Solo the same.

#### Scenario: Solo, a new friend and an old story
- **GIVEN** exactly one player, offline, who was caught by the coast guard on the second island
- **WHEN** Yusnavy joins them on the third
- **THEN** he never calls the capture out over his head, and speaks of it when the player talks to him

#### Scenario: Solo, one thing at a time
- **GIVEN** exactly one player, offline, with two companions who have news
- **WHEN** they have just talked to somebody ashore
- **THEN** nobody calls anything out for 20 s

### Requirement: A quarrel is heard from its first half
The rafters' quarrel ashore is written in rounds, and each round in pairs, a line and its answer, with one line more to end it. The answer SHALL come as soon as its line can have been read. When the next line would be an answer and more than two of the quarrel's pauses (7 s each) have gone by since the line before it, the quarrel SHALL go back to that line, at most once for the same line: the next time it goes on to the next pair. In every round alike. Solo the same.

#### Scenario: Solo, back an hour later
- **GIVEN** exactly one player, offline, who heard the first half of an exchange and walked away
- **WHEN** they come back after more than two turns
- **THEN** they hear the first half again, and then its answer

#### Scenario: Solo, past them for the third time
- **GIVEN** exactly one player, offline, who heard the same first half twice and walked away both times
- **WHEN** they come by again
- **THEN** they hear the first half of the next exchange, in the second round as in the first

### Requirement: Who already told you about her
Yamilé SHALL greet whoever has talked to Suset in this run and not to her as somebody she has heard of, and SHALL NOT introduce Suset to them. Solo the same.

#### Scenario: Solo, Suset first
- **GIVEN** exactly one player, offline, who has talked to Suset and never to Yamilé
- **WHEN** they talk to Yamilé
- **THEN** she says that Suset told her of them, and says her own name

### Requirement: Nobody trades a thing for the same thing
An offer that gives the very item the player holds out SHALL be dimmed in the trade window and SHALL say so in place of a price, and its pictures SHALL show no price either. Choosing it SHALL ask nobody and SHALL be answered in the window. The host SHALL refuse such an ask and take nothing. An offer that is sold out SHALL go on saying that. For a plant the party has not named, the offer of that plant SHALL be priced and sold as any other. The words SHALL fit in one row, for every trader's every offer, in Spanish and English and at both sizes of letters. One offline player reads and is refused the same.

#### Scenario: Solo, rope in hand
- **GIVEN** one offline player who holds 5 ropes out to Ramón
- **WHEN** they choose his rope
- **THEN** the window says that it is the same thing, they still hold 5 ropes, and his fishing line can be bought with rope as before

#### Scenario: An ask from an older window
- **GIVEN** the same player
- **WHEN** an ask to pay for his rope with rope reaches the host
- **THEN** nothing is taken and nothing is given

#### Scenario: Solo, an unnamed mushroom in hand
- **GIVEN** one offline player who holds beach mushrooms that nobody has named out to Ramón, who sells them
- **WHEN** the window opens, and they then buy his
- **THEN** no row says that it is the same thing, he sells it at its price, and it has its name from then on

### Requirement: One of a thing is not named in the plural
A price of one unit of the held item SHALL be told without naming it ("con 1 basta" / "one will do"), and the gift of one unit SHALL name the item as the top of the window does. A price of two or more SHALL count the item as before. One offline player reads the same.

#### Scenario: Solo, a coin in hand
- **GIVEN** one offline player who holds one coin out to Ramón, wary, whose rope costs one coin and whose fishing line costs two
- **WHEN** the window opens
- **THEN** the rope's row says that one will do, and the fishing line's says "2 coins"

#### Scenario: Solo, a gift of rope
- **GIVEN** the same player with rope in hand
- **WHEN** they read the gift's row
- **THEN** it says "Rope x1", not "ropes x1"

### Requirement: The worth stays in sight beside a long name
Where a row of the trade window would run past its room (the window's width for what is offered, the pictures for the prices and the gift), the item's name SHALL be cut with "…" and what the item is worth, or how many of it, SHALL show whole, in Spanish and English and at both sizes of letters. One offline player reads the same.

#### Scenario: Solo, a drink with a long name
- **GIVEN** one offline player in English with the homemade rehydration drink in hand
- **WHEN** a trade window opens
- **THEN** its first row ends in "(worth 2)" and the gift's in "x1"

### Requirement: What falls at any hour names no sun
The lines a player says as thirst, hunger, energy or Ánimo drops SHALL NOT blame or name the sun, in either language, because those meters drop at night and under a roof too. The lines of heat and of a burnt skin MAY.

#### Scenario: Solo, thirsty at sea at night
- **GIVEN** one player, offline, on the raft at midnight
- **WHEN** thirst drops under half
- **THEN** whatever they say speaks of water and not of the sun

### Requirement: A kept run remembers what is still to be called out
A hunger that a companion kept to itself because the guard was ashore SHALL come back with a kept run as still to be called out, and SHALL be called out once, if it is still there. A run kept before this SHALL go on as it did.

#### Scenario: Solo, put away before the shout
- **GIVEN** exactly one player, offline, whose companion got hungry with a squad on the beach, and who left for the next island before it could say so
- **WHEN** the run is left for later and gone on with
- **THEN** the companion calls out its hunger, once

### Requirement: The note says what the talk told
When the first talk of a run with a person opens in a state for which their libreta file has a pool of its own (`met_<state>`), the line that their first talk writes SHALL come from that pool, unless the player knows them from an earlier run. Whoever has a line about them already in this run's libreta SHALL get no line of such a pool. Ramón met by his boat SHALL have one, which speaks of him and the boat and not of his son. Solo, offline, the same.

#### Scenario: Solo, met by the boat
- **GIVEN** exactly one player, offline, who never met Ramón and talks to him first by his boat
- **WHEN** the talk is closed
- **THEN** the libreta gains one line, about him and La Esperanza II

#### Scenario: Solo, met by the traps
- **GIVEN** exactly one player, offline, whose first talk with Ramón is on the reef
- **WHEN** the talk is closed
- **THEN** the libreta gains a line of the pool of any first meeting

#### Scenario: Solo, by the boat and then by the traps
- **GIVEN** exactly one player, offline, who met Ramón by his boat on one island and talks to him by his traps on the next
- **WHEN** that talk is closed
- **THEN** the libreta has two lines about him, one of each pool

#### Scenario: Solo, by the traps and then back at the boat
- **GIVEN** exactly one player, offline, who met Ramón by his traps and is taken back to the coast cay by a capture
- **WHEN** they talk to him by his boat
- **THEN** he greets them as somebody he knows, and the libreta gains no line about him

### Requirement: A quarrel told whole is left for a good while
Once every round of the quarrel of "A quarrel comes in rounds" was told on an island, the camp SHALL rest `argue_again_s` (300 s, data) before the first round comes again. Between two other rounds the rest SHALL stay `argue_rest_s`. Solo, offline, the same.

#### Scenario: Solo, building beside them
- **GIVEN** exactly one player, offline, who works beside the camp until its last round is over
- **WHEN** they go on working there
- **THEN** nobody shouts for 300 s, and then the first round begins

### Requirement: A lobster in a red tide
While the red tide is on, Ramón's words as he pays for the wood that mends his trap (`ramon_la_nasa`) SHALL say that the lobster is not to be eaten in a red tide and is good on a cay with clean water, to a stranger, to whoever he knows from another run, and quietly with a guard looking on. What he gives SHALL NOT change. Solo, offline, the same.

#### Scenario: Solo, paid in a red tide
- **GIVEN** exactly one player, offline, who brings Ramón two pieces of driftwood for his trap on a reef with the red tide
- **WHEN** he pays
- **THEN** they get the rope and the lobster, and are told to save it for a cay with clean water

### Requirement: Whoever a friend brought along says who they are
A player whose first talk of the run with a companion comes when it already goes with the party SHALL be told, once a run and in one handwritten line of that companion's own (the state `presento`), who it is and what the deal with the party is. A player who met that companion in an earlier run ("NPC memory") knows both and SHALL NOT be told. Whatever cannot wait SHALL come first: a need, a cure or a hand-over, a favour paid, the guard ashore, a patrol boat about to show, a loss it has not told that player ("A need told once"), the hurricane while it blows; the introduction then waits for the next talk. It SHALL come before the small talk between companions, the news and its own small talk. It SHALL be said only while the party has two players or more, and what is still to be said SHALL come back with a saved run. A talk with a companion that goes with the party SHALL NOT be a first meeting for the libreta. Every companion SHALL have that line in Spanish and English, no longer than a call window holds, and SHALL ask in it for nothing that may be settled already. Exactly 1 player, offline, took every companion along and hears none of them.

#### Scenario: A friend's companion
- **GIVEN** a host whose player brought El Chino along, and a client whose player never talked with him
- **WHEN** the client's player talks to him while he is hungry, and again once he has eaten
- **THEN** the first talk is about his hunger, the second is his introduction, a third is small talk, and the client's libreta gets no page about him

#### Scenario: Somebody has died
- **GIVEN** the same two, a player who died on this island, and a client's player he has told neither that nor who he is
- **WHEN** the client's player talks to him, and again
- **THEN** the first talk is about who is missing and the second is his introduction; with the hurricane blowing, it waits until it has gone

#### Scenario: Friends for several runs
- **GIVEN** a host whose player brought El Chino along, and a client whose player met him in an earlier run
- **WHEN** the client's player talks to him
- **THEN** he does not introduce himself, and the talk is his news or small talk

#### Scenario: Who took him along
- **GIVEN** the same party
- **WHEN** the host's player talks to him
- **THEN** he does not introduce himself

#### Scenario: Solo
- **GIVEN** one offline player with El Chino in the party
- **WHEN** they talk to him three times
- **THEN** each time it is his small talk

### Requirement: An errand a friend did
When a player pays a favour, every other player who had heard its offer or its reminder, in the NPC's own words or in those it says under an inspector's eye ("Watched lines"), and is on the island SHALL read, once, who did it and whose errand it was ("Papo ya cumplió ese encargo: lo de Ramón." / "Papo already took care of that errand: the one for Ramón."), each in their own language. A player who was never asked, who is off the island, or who joins later SHALL read nothing, and neither SHALL whoever paid. Solo: the lone player hears the thanks, as ever.

#### Scenario: Both were asked, one brings it
- **GIVEN** a host and a client whose players both heard Ramón ask for wood
- **WHEN** the host's player brings it
- **THEN** the client reads who did it and whose it was, and the host reads nothing

#### Scenario: Asked under the inspector's eye
- **GIVEN** the same two on a reef where Garrido stands and nobody has bribed him, so that Ramón asked both in a low voice
- **WHEN** the host's player brings the wood
- **THEN** the client reads who did it and whose it was

#### Scenario: Solo, asked under the inspector's eye
- **GIVEN** exactly one offline player on a reef where Garrido stands and nobody has bribed him
- **WHEN** Ramón asks them for wood in a low voice
- **THEN** their libreta lists the errand, as it does without Garrido

#### Scenario: Only one was asked
- **GIVEN** the same two, and an errand only the host's player heard of
- **WHEN** the host's player does it
- **THEN** the client reads nothing

#### Scenario: Solo pays a favour
- **GIVEN** one offline player who was asked for Ramón's wood
- **WHEN** they bring it
- **THEN** they hear his thanks and no notice shows

### Requirement: Whoever comes after a friend settled
A player who first meets a person the party has already settled with SHALL NOT be asked for it again. The informer paid for the day (`greet_paid`) and the inspector bribed for the day (`greet_bribed`) SHALL greet them as somebody whose people have paid, and say until when it lasts; to a player who met them in an earlier run ("NPC memory") each SHALL say so in other words that do not present him, and so SHALL the inspector to a player of a party already fined in this run, or from which somebody ran ("The inspector knows whom he has stopped"). These greetings answer this run, so they come before those a known face hears. The boatman whose motor runs SHALL greet them with the parts and, while it is still to be had, the tow, before any greeting for a face he knows, and SHALL NOT speak of the motor as broken after it. Once his tow has left with others he SHALL say so to whoever talks to him, and ask for no parts nor speak of the rope. Nothing about what is owed, taken or paid changes. Solo: the lone player pays after being greeted, so hears the greetings as they were.

#### Scenario: The tribute was paid
- **GIVEN** a host whose player paid Eusebio today, and a client whose player has not met him
- **WHEN** the client's player talks to him
- **THEN** he says that their people have already brought it and that it lasts until sunup, and asks for nothing

#### Scenario: The tribute was paid, and he knows the face
- **GIVEN** the same, but the client's player met Eusebio in an earlier run
- **WHEN** the client's player talks to him
- **THEN** he does not say his name: he keeps their page up to date, their people have already brought it, and it lasts until sunup

#### Scenario: The motor runs
- **GIVEN** a host whose player brought Yoyo all his parts
- **WHEN** the client's player meets him
- **THEN** he says that the motor runs and to tie the raft to his stern, and asks for no parts

#### Scenario: The tow has left
- **GIVEN** a host whose player brought Yoyo all his parts and set off with his tow, and a client whose player stayed
- **WHEN** the client's player talks to him, for the first time or again
- **THEN** he says that the motor runs and that today's tow has left, and asks for nothing

#### Scenario: Fined, and paid for by a friend
- **GIVEN** a party that Garrido has fined, and a friend who then paid him in advance
- **WHEN** another player meets him
- **THEN** he does not present himself: a fine is in his book, the group has paid too, and it lasts until dawn

#### Scenario: Solo meets the informer
- **GIVEN** one offline player who has not met Eusebio
- **WHEN** they talk to him
- **THEN** he greets them and asks for his tribute

### Requirement: Who robbed them
When a camp of balseros or the broken raft's tubes are robbed, whoever did it SHALL read that they did ("Les robaste a los otros balseros. A nadie le cae bien."), and every other player on the island SHALL read who it was, each in their own language. A player who is off the island, and pays nothing for it, or who joins later reads nothing ("The other balseros on every peer"). Solo: the lone player reads that they did it.

#### Scenario: A client robs the camp
- **GIVEN** a host and a client, Papo, on an island with the camp
- **WHEN** Papo takes everything
- **THEN** he reads "Les robaste a los otros balseros…" and the host reads "Papo le robó a la gente del campamento…"

#### Scenario: Solo robs them
- **GIVEN** one offline player at the camp's pile
- **WHEN** they take everything
- **THEN** they read that they robbed the other balseros

### Requirement: A friend reads who was robbed
When the smugglers shove off after emptying somebody's bag, every other player on the island SHALL read who it was, by name, and, when they are on their feet with something in the bag, that they can share ("La lancha sin luces dejó a Yuni sin na' en la jaba y se fue. Comparte lo tuyo."), in place of the notice that the crew left, which the robbed player reads. Whoever died, lies on the ground, is held or carries nothing reads who it was and no more, and whoever is off the island reads nothing. When they took nothing from anybody, everybody reads the crew's notice. With exactly 1 player, offline, the crew's notice is the only one.

#### Scenario: One of two
- **GIVEN** Yuni marked by the crew with two ropes in the bag, and Papo far away with a coconut in his
- **WHEN** they rob her and leave
- **THEN** Papo reads that they cleaned out Yuni, and Yuni that they left

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, robbed
- **THEN** they read that the crew left

### Requirement: A talk outlives an invitation
When somebody who is talking to a player joins the party, because another player invited them or because this one has just won them over with a meal or a favour, the talk SHALL go on to its last line on that player's screen. It closes for the reasons it had before (a blow, the ground, a screen, walking off), and when its speaker leaves the island. With exactly 1 player, offline, the same: whoever invites has heard it all by then, and Yunior's and Ramón's answers, which come as they join, are read whole.

#### Scenario: Invited while he talks
- **GIVEN** Papo reading the second of three lines of Old Tomás
- **WHEN** Yuni says "Vente conmigo"
- **THEN** Papo can read the third

#### Scenario: Won over by a meal
- **GIVEN** exactly one player, offline, who gives Yunior a cooked fish
- **WHEN** he joins, saying that he goes along
- **THEN** the player reads his answer to its last line

#### Scenario: Whoever leaves
- **WHEN** the one who talks shoves off
- **THEN** the talk closes

### Requirement: Told in a talk, not shouted after it
News a companion told a player in a talk SHALL NOT be called out over that companion's head on the same island. Another companion may still call it, and that one may on the next island, to whoever has not heard it. With exactly 1 player, offline, a companion already never repeats a piece of news to the same player.

#### Scenario: Yuni has just heard it
- **GIVEN** Tania telling Yuni in a talk that she did a favour and did not post it
- **WHEN** Papo, who has not heard it, walks up to Tania
- **THEN** Tania does not say it over her head, and says it if he talks to her

### Requirement: The informer who has already reported
A first talk with the informer after he has reported the party SHALL say that he has, and that a tribute still brings his hand down, and SHALL NOT offer to look away in exchange for one as if in time. The tribute's rules are the same. With exactly 1 player, offline, the same.

#### Scenario: Met too late
- **GIVEN** exactly one offline player whom Eusebio saw and reported before they talked
- **WHEN** they talk to him for the first time
- **THEN** he introduces himself, says that he has already raised his hand and that a little something lowers it

### Requirement: The boatman's going is told as it is
When the boatman leaves with his motor mended, the notice of it SHALL say that he waits out at sea for the tow only while the run still has it. Once a raft has left with it, whoever is still on his island SHALL read that he left with the motor coughing, and no word of a tow or of waiting, in Spanish and in English. It reads the run's own flag, the same on every peer. To a player who has not talked to him since they joined every notice of his going SHALL speak of a boatman, and not name him. Solo: until the lone player leaves with it the tow is there, and they read the first; sent back to his island after a crossing that used it, they read the second.

#### Scenario: A friend left with the tow
- **GIVEN** a party of two whose first raft left with Yoyo's tow, and a player who had talked to him and stayed on his island
- **WHEN** dusk starts and he leaves
- **THEN** the notice reads "Yoyo salió con el motor tosiendo. El motor se despidió por los dos."

#### Scenario: Solo, with the tow still there
- **GIVEN** one offline player who mended his motor and has not left yet
- **WHEN** dusk starts and he leaves
- **THEN** the notice says that he waits out at sea for the tow

#### Scenario: Solo, never met
- **GIVEN** one offline player who never talked to the boatman of their island
- **WHEN** dusk starts and he rows off
- **THEN** the notice reads "Un lanchero se fue a remo. El motor va con él, de pasajero."

### Requirement: Told once in each way
Of the ways a person has to tell a topic of "Word gets round", the one told SHALL be one that this person has said to nobody in this run, while there is one; between those, the one the player has not read, or read longest ago. What was said SHALL come back with a saved run. Solo, offline, the same: a topic is told once.

#### Scenario: One in a talk, the rest out loud
- **GIVEN** two players, one of whom was told by El Chino of the coast guard's paper in a talk
- **WHEN** he calls it out on the next island for the other
- **THEN** he says it in another way

#### Scenario: Solo
- **GIVEN** exactly one player, offline, with El Chino and that same news
- **WHEN** they talk to him twice
- **THEN** he tells it once, in a way they had not read before

### Requirement: The libreta writes what the talk held
The pages the libreta writes of a first talk with Yunior, El Chino, Ramón, the lady of the cay, Tomás, the tourist, Yamilé, Marisol and the motor crew SHALL tell of no question, answer, payment or state of their favour that such a talk does not always hold, a friend's favour done before included. Solo, offline, the same.

#### Scenario: Solo, a first talk with Yunior
- **GIVEN** exactly one player, offline, whose first talk with Yunior has just closed
- **WHEN** the libreta writes of him, with any run seed
- **THEN** its line quotes nothing that he did not say

#### Scenario: After a friend fixed the motor
- **GIVEN** two players, one of whom has settled the motor crew's quarrel
- **WHEN** the other talks to the crew for the first time
- **THEN** the crew's greeting and the libreta's page speak of no motor that will not start

### Requirement: Tomás answers the way out
When Tomás will not follow a leader who leaves by swimming (the route "Binoculars and swim"), his words SHALL be about swimming and not about a raft, in at least two ways. Solo, offline, the same.

#### Scenario: Solo, swimming off
- **GIVEN** exactly one player, offline, with Tomás along and binoculars in the bag, on a cay with a route to swim
- **WHEN** they swim away
- **THEN** he says that he does not swim at his age, and stays

### Requirement: Under his eye Ramón goes by the day all the same
While inspector Garrido watches Ramón, the words that replace Ramón's own SHALL be chosen by the same conditions as his own are: under a red tide the watched thanks for the mended trap SHALL say not to eat the lobster here, and not to eat it before the inspector looks. The same with exactly 1 player, offline.

#### Scenario: Solo, red tide and the inspector
- **GIVEN** one offline player on Ramón's reef under a red tide, with Garrido there and not bribed
- **WHEN** they hand Ramón the wood
- **THEN** he says, in a low voice, to keep the lobster for a cay with clean water

### Requirement: Caridad introduces herself once
Caridad's greeting for a *Maestro*, in which she says who she is, SHALL be for a player she has never met. A *Maestro* she knows from another run SHALL be greeted as anybody she knows is; the medal goes to any *Maestro* all the same, in words that do not count on that first greeting. The same with exactly 1 player, offline.

#### Scenario: Solo, a second run as a Maestro
- **GIVEN** one offline player, a *Maestro*, who met Caridad in an earlier run
- **WHEN** they talk to her for the first time in this one
- **THEN** she greets them as somebody she knows, and hands over the medal when the lamp is filled

### Requirement: Marisol refuses a swim as a swim
A swim that leaves without Marisol SHALL be refused in words about swimming that say what she waits for (a raft), and not in those for a vessel she will not climb on. The same with exactly 1 player, offline.

#### Scenario: Solo, the buoy lane
- **GIVEN** one offline player with Marisol beside them
- **WHEN** they leave by the swimmers' way
- **THEN** she calls out that seven months along she does not swim, and that she waits for the raft

### Requirement: Nobody is told to tie a raft that is not there
What a person says of the hurricane that is coming SHALL be true whether or not there is a raft on the beach, and whether or not it is tied: it asks for the raft before it says where to tie one, or speaks of whatever the listener has. What a companion says of a raft that broke on the crossing SHALL hold before and after the next one is built. The same with exactly 1 player, offline.

#### Scenario: Solo, a storm key reached without a raft
- **GIVEN** exactly one player, offline, on the storm key before the hurricane, with no raft on its beach
- **WHEN** they talk to Rosita twice
- **THEN** no line of hers says that they have a raft

#### Scenario: Solo, the next raft built already
- **GIVEN** exactly one player, offline, whose raft broke on the crossing and who has built another
- **WHEN** Ramón, who sails with them, speaks of the broken one
- **THEN** he does not tell them to build one

### Requirement: Ramón's first page holds with the photo in hand
The page that the libreta writes after a first talk with Ramón by his traps SHALL say only what holds whichever of his greetings there was heard: who he is, the traps he minds there, and a blue raft that weighs on him. The same with exactly 1 player, offline.

#### Scenario: Solo, met with the photo in hand
- **GIVEN** exactly one player, offline, who first talks to Ramón with his son's photo in the bag
- **WHEN** the libreta writes its page on him
- **THEN** the page names Ramón and a blue raft, and does not say that he asked about it, how long ago the boy left or what the sea answers him

### Requirement: Under his eye Ramón knows who he is talking to
While inspector Garrido watches Ramón, what Ramón says in a low voice SHALL fit whoever hears it as his own words do: whoever already holds his four traps is asked to hand them over, not to go and haul them; and whoever knows him from an earlier run is reminded of how the catch is cured, not taught it, under a red tide too. The same with exactly 1 player, offline.

#### Scenario: Solo, an old acquaintance
- **GIVEN** one offline player who met Ramón in an earlier run, on his reef with Garrido there and not bribed
- **WHEN** they hand Ramón the wood
- **THEN** he tells them, in a low voice, not to forget how the catch is cured

#### Scenario: A friend with the traps in the bag
- **GIVEN** a host and a client on Ramón's reef with Garrido there and not bribed, the favour asked of the host
- **WHEN** the client, who has not talked to Ramón yet, holds his four traps and talks to him
- **THEN** he asks for the traps in a low voice, and does not send the client to the shallows

### Requirement: The señora offers no trade with nothing left to tell
Whoever greets the señora of the cay for the first time once the party has told her the three stories SHALL hear that the water is gone and that the shade is free, and no offer of water for a story, whether she knows them from an earlier run or not. With exactly 1 player, offline, this is never met: the greeting comes before the stories.

#### Scenario: The friend who comes late
- **GIVEN** a host who has told her the three stories and a client who has not talked to her
- **WHEN** the client talks to her
- **THEN** she says that the others already told her the three, and offers nothing

### Requirement: What a text says of a rule is the rule
The texts below SHALL say what the game does, in both languages; whoever changes the rule changes the words:
- the norte: with no sun the still stops, and that is all the water that stops;
- the crocodile, in the album and in the tip after a death: it hunts at night and in fog;
- the iguana's page: on its tail side it sees little, and at midday next to nothing;
- the needlefish: nobody can light the stove at sea or put it out, so its first sight speaks only of one that already burns, and its hint is to set off at night with none lit, or to hold a torch away from it;
- the almendrón: a squall tears a good piece off it and does not sink it;
- the storm cay's chair, in the ending not yet seen: there is one where the cay has the family's house;
- the libreta among the mangroves: the guard does not see whoever hides in the roots;
- the player's own voice at sea: a hide does not heal by itself there;
- the quarry's pit: it holds old rainwater from the start;
- whatever gets somebody up from the ground gets up whoever is down, a teammate or not.

#### Scenario: Solo, a norte over the still
- **GIVEN** exactly 1 player, offline, on the day the sky closes
- **WHEN** the norte is announced
- **THEN** they read that the still does not drip, and never that there is no water to be had

#### Scenario: Solo, fog on the river
- **GIVEN** exactly 1 player, offline, who died to a crocodile by day in fog
- **WHEN** the summary gives its tip
- **THEN** it says "De noche o con neblina"

### Requirement: In the hurricane nobody sends the player to the ground
While the island's hurricane blows, what a companion says of it SHALL never send the player to the ground or face down: lying down in the open protects from nothing. Whoever gives an order SHALL say a roof or inside, in words that hold for somebody in the open and for somebody already under cover.

#### Scenario: Solo, eight who give an order
- **GIVEN** exactly 1 player, offline, with a companion on the storm cay
- **WHEN** they talk while the hurricane blows
- **THEN** Papo, Dayana, Marisol, Yusnavy, Tania, Tomás, Alfredo and El Chino each say a roof or inside with their own joke, and Ramón and Yunior give no order

### Requirement: Caridad's own light
Whoever knows Caridad from another run SHALL hear of a lighthouse with no power, and not of one that is dark: she may have lit it by hand that very night. She SHALL offer the lesson for a night with stars, and put it off to wherever the sky clears.

#### Scenario: Solo, the lamp is lit
- **GIVEN** exactly 1 player, offline, who has known Caridad before, on a night when her lamp burns
- **WHEN** they greet her
- **THEN** no greeting says that the lighthouse is dark or has not been lit
