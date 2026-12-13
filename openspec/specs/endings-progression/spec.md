# endings-progression

## Purpose
Run structure, chain branching, endings and between-run keepsakes.

## Requirements

### Requirement: Run structure
A run SHALL be 6–8 islands: sandbar, coast, then 3–5 from the mid/far chains with branching, then the final approach. The run seed determines the branch graph; players choose at branch points when two routes lead to different chains. The secret cay (secret-cay) is an optional off-graph detour, at most once per run: it is not one of the 6–8 islands, takes no island index and is no branch, and after it the party goes on to the island it was heading for. A 1-player run counts the same way. (Changes docs/GAME_DESIGN.md §2 "Run length" and the run length in docs/ISLANDS.md.)

#### Scenario: Run length
- GIVEN a new run seed
- WHEN the branch graph is generated
- THEN every path through it is sandbar, coast, 3–5 islands from the mid/far chains, then the final approach (6–8 islands)

#### Scenario: The detour is not an island
- GIVEN a 1-player run that leaves island 4 for the secret cay and leaves the cay for the island it was heading to
- WHEN the run's islands are counted
- THEN the cay is not among them, the island after the cay is island 5, and the path is still 6–8 islands

### Requirement: Ending selection
When a run ends on land or by `devuelto`, the game SHALL select an ending from flags in priority order: `devuelto` (whole party captured on the final crossing) → `el_nino` (Yunior alive) → `solo` (exactly one survivor, any party size) → `todos` (at least one companion met; all met companions and NPC allies alive) → `los_que_llegamos` (any other outcome). Survivors are the players and companions who reach land. Each ending has a handwritten scene with slots filled by who is present.

#### Scenario: Todos
- GIVEN Ramón came along, Caridad's lamp was lit, Dayana and Papo are alive, Yunior was never met
- WHEN the party reaches land
- THEN the `todos` ending plays with Ramón, Dayana and Papo on the beach and Caridad in the credits

#### Scenario: Lone balsero
- GIVEN a 1-player run in which no companion was met
- WHEN the player reaches land
- THEN there is 1 survivor and the `solo` ending plays

#### Scenario: Solo player brings a companion
- GIVEN a 1-player run in which Dayana was met and is alive
- WHEN the player and Dayana reach land
- THEN there are 2 survivors and the `todos` ending plays with Dayana on the beach

#### Scenario: Solo player loses a companion
- GIVEN a 1-player run in which Dayana and Papo were met and Papo died
- WHEN the player and Dayana reach land
- THEN there are 2 survivors and the `los_que_llegamos` ending plays

#### Scenario: Last survivor of a party
- GIVEN a 4-player run in which 3 players died and no companion is with the last player
- WHEN that player reaches land
- THEN there is 1 survivor and the `solo` ending plays

### Requirement: Keepsakes
Keepsakes SHALL unlock per `docs/GAME_DESIGN.md` §14, persist in `user://profile.cfg`, and be chosen (max 2) at run start. In co-op each player brings their own.

#### Scenario: Choosing keepsakes
- GIVEN a profile with three unlocked keepsakes in `user://profile.cfg`
- WHEN a run starts
- THEN the player can choose at most 2 of them

### Requirement: Difficulty baseline
Run 1 SHALL use full difficulty: no drain reductions, full patrol rate, no tutorial beyond the intro.

#### Scenario: First run
- GIVEN a new profile
- WHEN run 1 starts
- THEN meters drain at full rate, patrols run at full rate, and no tutorial plays after the intro

### Requirement: Experiencia levels (world easing)
Each death SHALL add one Experiencia level (max 8), persisted in `user://profile.cfg`. Per level the world SHALL apply: thirst and hunger drain ×0.97 (compounding, min ×0.76), patrol period +10 s, +1 driftwood and +1 coconut per island, downed timer +5 s. A win SHALL subtract 2 levels (min 0). In co-op the host's level applies to the world; each player's own level applies to their downed timer. The secret cay is not an island for the per-island driftwood and coconut: its contents never grow with levels, solo or co-op. (Changes docs/GAME_DESIGN.md §14 "Difficulty and carry-over".)

#### Scenario: Fourth run
- GIVEN three deaths and no wins
- WHEN a new run starts
- THEN thirst drains at 0.913/min base, patrols loop every 3:30, and the sandbar spawns 11 driftwood and 13 coconuts

#### Scenario: No bonus on the cay
- GIVEN a 1-player run at Experiencia level 3
- WHEN the party lands on the secret cay
- THEN it holds its 7 coconuts and its listed driftwood, with no extra driftwood or coconut

### Requirement: Experiencia carry-over
On death the game SHALL persist to `user://profile.cfg`: 50% of skill XP earned that run per skill (floor), all plant identifications, escape routes used (per chain), 50% of NPC trust earned, all NPC-taught recipes, and POI map knowledge for chains reached. On a win it SHALL persist 100% of skill XP and trust. Carried skill XP SHALL NOT raise a skill above level 3 unless a run earned it. No map knowledge, route or hiding spot from the secret cay or its pieces (secret-cay) is ever carried, solo or co-op. (Changes docs/GAME_DESIGN.md §14 "Difficulty and carry-over".)

#### Scenario: Death on island 3
- GIVEN a run that earned 40 fishing XP, identified manchineel and used the turtle route on the reef chain
- WHEN the party dies on island 3
- THEN the next run starts with 20 fishing XP, manchineel already identified, and the turtle route shown as discovered on the first reef-chain island

#### Scenario: The cay leaves no trace
- GIVEN a 1-player run that found both pieces, visited the secret cay, left it by raft and died on island 5
- WHEN the next run starts
- THEN the profile holds no map knowledge, route or hiding spot from the cay or the pieces

### Requirement: Experiencia points
Each island reached SHALL grant 1 Experiencia point (banked, max 12). At run start the player SHALL spend points on permanent boosts from a fixed list (+10 max thirst, +1 inventory slot, +10 s downed timer, start with a known plant, start with 1 rope); unspent points stay banked. In co-op each player spends their own. The secret cay is not an island reached and grants no point, solo or co-op. (Changes docs/GAME_DESIGN.md §14 "Difficulty and carry-over".)

#### Scenario: Bank cap
- GIVEN a player with 11 banked Experiencia points
- WHEN the party reaches two more islands
- THEN the player has 12 banked points

#### Scenario: The detour pays nothing
- GIVEN a 1-player run whose player has 3 banked Experiencia points
- WHEN they reach the secret cay and then the island they were heading to
- THEN they have 4 banked points

### Requirement: NPC memory
Important NPCs SHALL read carried trust and greet returning players differently (`returning: true` in the AI context; handwritten variants for minor NPCs).

#### Scenario: Returning player
- GIVEN carried trust with an important NPC from a previous run
- WHEN a player talks to that NPC in the new run
- THEN the AI context includes `returning: true`

### Requirement: Seeds and dailies
Players SHALL be able to enter a seed; the daily run uses the UTC date. Seeded runs do not unlock keepsakes.

#### Scenario: Seeded run
- GIVEN a run started from an entered seed
- WHEN a keepsake's unlock condition is met
- THEN the keepsake is not unlocked

### Requirement: Challenges
Challenge toggles (no fire, storm season, sinking raft, patrols everywhere) SHALL modify generation and rules, and are recorded on the run summary. Patrols everywhere places no patrol on the secret cay, which is never generated; the other toggles apply there as on any island. The same holds with 1 player. (Changes docs/GAME_DESIGN.md §14 "patrols on every island".)

#### Scenario: No-fire challenge recorded
- GIVEN a run with the no fire challenge on
- WHEN the run ends
- THEN the run summary records the no fire challenge

#### Scenario: No patrol on the cay
- GIVEN a 1-player run with the patrols everywhere challenge on
- WHEN the party lands on the secret cay
- THEN no patrol is on it

### Requirement: Run summary
On death or ending, a summary SHALL show islands reached, days survived, companions saved and lost and texts found once there are any to count ("Run summary totals"), and for each player the cause of death with its Cuban one-liner, or for a survivor the route they left by with theirs. Islands reached never counts the secret cay, solo or co-op. (Counts islands as docs/GAME_DESIGN.md §2 "Run length" does.)

#### Scenario: Death summary
- GIVEN the party dies
- WHEN the summary shows
- THEN it lists islands reached, days survived, and the cause of death with its Cuban one-liner, and companions and texts only if there are any

#### Scenario: The cay is not listed as an island
- GIVEN a 1-player run that reached island 4, visited the secret cay, and died on island 5
- WHEN the summary shows
- THEN it lists 5 islands reached

### Requirement: Devuelto
A `devuelto` ending (every living player captured on the final crossing) SHALL end the run as a loss: it counts as a death, so it adds one Experiencia level and persists the death carry-over (50%), and it is not a win, so no levels are removed. It SHALL unlock the *Pluma de galleguito* keepsake (docs/GAME_DESIGN.md §13, §14), except in a seeded run.

#### Scenario: Solo player returned
- GIVEN a 1-player run at Experiencia level 2 that earned 40 fishing XP, on an unseeded run
- WHEN the final patrol captures the player and `devuelto` plays
- THEN the profile is at level 3, carries 20 fishing XP, and has the Pluma de galleguito keepsake unlocked

### Requirement: Solo last stand from Experiencia
For a player with no other living player (a 1-player run, or the last one alive), the downed-timer rewards SHALL lengthen the solo last-stand window that survival-meters defines: 12 s base on land (none at sea), +5 s per Experiencia level and +10 s with the downed-timer boost. The Medalla de la Caridad revive goes with this window but fires at 0 health before it starts (survival-meters), so it works on run 1 too. (Changes docs/GAME_DESIGN.md §14, whose base was 0 s.)

#### Scenario: Run 1 solo
- GIVEN a new profile with Experiencia level 0 and no boosts
- WHEN a 1-player run starts
- THEN the player's last-stand window is 12 s on land and 0 s at sea

#### Scenario: Eased solo
- GIVEN a profile at Experiencia level 4 that bought the +10 s downed-timer boost
- WHEN a 1-player run starts
- THEN the player's last-stand window is 42 s on land and 30 s at sea

### Requirement: Cause of death on the run summary
The run summary SHALL show one row per player: the name and fate, then a Cuban one-liner (for a player who died, the one for their cause, survival-meters "Cause ids" or `removed`; for a survivor, the one for the route they left by, "Survivor one-liners"), then one tip line that stays empty and hidden until something sets it. Each row's entry SHALL carry the cause as the field `cause`, empty for a survivor, whose row shows the route they left by. Solo shows the one row; co-op shows living players in peer order, then removed players in removal order.

#### Scenario: A solo death by thirst
- **GIVEN** a 1-player run with run seed 0
- **WHEN** the player dies of thirst and the summary shows
- **THEN** the one row reads "Balsero: Murió (sed)", its entry's `cause` is `thirst`, its one-liner is line `death_thirst_1` and its tip line is hidden and empty

#### Scenario: Every player's fate in co-op
- **GIVEN** a run with run seed 0 in which Balsero died of thirst, a reef shark killed Dayana while she was downed, and Papo was removed after a disconnect
- **WHEN** the summary shows
- **THEN** the rows read "Balsero: Murió (sed)", "Dayana: Murió (Tiburón de arrecife)" and "Papo: Murió (desconexión)", in that order, with the one-liners `death_thirst_1`, `death_reef_shark_1` and `death_removed_1`

#### Scenario: A survivor
- **GIVEN** a 1-player run with run seed 0 whose player left the coast cay by raft
- **WHEN** the summary shows
- **THEN** their row reads "Balsero: Sobrevivió (se fue en: Balsa)", their `cause` is empty and their one-liner is line `arrival_raft_1`

### Requirement: Death one-liners
The death one-liners SHALL be content: one DEATH_LINES dialogue, `game/resources/dialogue/death_one_liners.tres`, with one state per cause id and 20 lines (thirst 4, drowning 4, reef_shark 4, land_crab 2, removed 3, other 3), each in Spanish with an English translation that keeps the slang, and a soft variant where it swears. A cause with no lines uses the `other` lines. Changing a line is a content edit. Solo and co-op read the same lines.

#### Scenario: The content check
- **GIVEN** the shipped content
- **WHEN** the content is validated
- **THEN** there are no problems, the 20 lines split by cause as listed, every line has Spanish and English of at most 120 characters, and every line that swears has a soft variant

#### Scenario: A creature without lines
- **GIVEN** a cause `barracuda` with no lines of its own and run seed 0
- **WHEN** its one-liner is picked
- **THEN** it is `death_other_1`

### Requirement: One-liner picked by the run seed
A cause SHALL pick its one-liner from the run seed: the n-th player (counting from 0) in the summary with that cause gets line number (run seed + n) modulo the cause's line count, so two players with one cause get different lines while there are enough. The host rolls a new run seed at every run start and sends it with the world state, so every peer, a late joiner included, shows the same line. With 1 player the first player of a cause is n = 0.

#### Scenario: Pinned by the seed
- **GIVEN** run seed 5 and four thirst lines
- **WHEN** one player dies of thirst
- **THEN** the one-liner is `death_thirst_2`

#### Scenario: Two players with one cause
- **GIVEN** run seed 0
- **WHEN** two players die of thirst
- **THEN** the first in the summary gets `death_thirst_1` and the second `death_thirst_2`

#### Scenario: The same line on every peer
- **GIVEN** a host and a client in a run with run seed 7
- **WHEN** the client joins
- **THEN** the client's world state has run seed 7, so both summaries pick the same lines

### Requirement: Run summary totals
The run summary SHALL show islands reached (the islands the party stood on this run, the sandbar being 1), days survived (the day the clock showed when the run ended, starting at 1) and how long the run lasted. Companions saved and lost show only while either is above 0, and texts found only while above 0; until npcs-dialogue adds companions and found texts, neither line shows. A joiner shows the host's island count. 1 player and co-op show the same totals.

#### Scenario: A first day on the sandbar
- **GIVEN** a 1-player run that ends on the sandbar on day 1 after 3 minutes
- **WHEN** the summary shows
- **THEN** it reads "Islas: 1", "Días: 1" and a length of 3:00, and shows no "Compañeros" or "Textos" line

#### Scenario: After the coast cay
- **GIVEN** a 1-player run that reached the coast cay and ends on day 2
- **WHEN** the summary shows
- **THEN** it reads "Islas: 2" and "Días: 2"

#### Scenario: A joiner on the coast cay
- **GIVEN** a host on the coast cay
- **WHEN** a client joins
- **THEN** the client counts 2 islands reached

#### Scenario: Companions to count
- **GIVEN** a 1-player summary with 1 companion saved and none lost
- **WHEN** it shows
- **THEN** it reads "Compañeros: 1 salvados, 0 perdidos" and shows no "Textos" line

### Requirement: Restart from the summary
A 1-player run summary SHALL offer "Otra vez", which starts a fresh solo run at once (offline, with no title or lobby in between), beside "Volver al inicio". A co-op host's summary offers "Otra vez" too ("Rematch from a co-op summary"); a client's offers only "Volver al inicio", and a client's summary stays on screen when the host leaves.

#### Scenario: The solo buttons
- **GIVEN** a 1-player run that has ended
- **WHEN** the summary shows
- **THEN** "Otra vez" has the focus and "Volver al inicio" sits beside it

#### Scenario: The host leaves after the run
- **GIVEN** a client on its run summary
- **WHEN** the host goes back to the title
- **THEN** the client's summary stays, says the host closed the game, offers only "Volver al inicio", and that returns to the title

### Requirement: A fresh run starts clean
A run started from the summary SHALL start as a run from the title does: full meters and no cause of death, day 1 at 06:00, calm with nothing warned, the sandbar with its own pick-ups and creatures, no crossings, removed players or waiting riders, a new run seed and 1 island reached. Nothing from the run before stays, on the host or on any client of a rematch. This is tested with 1 player, and with a host and a client.

#### Scenario: Solo again
- **GIVEN** a 1-player run that reached the coast cay, ended on day 2 and left a crossing shark circling
- **WHEN** the player picks "Otra vez"
- **THEN** a run starts on the sandbar on day 1 at 06:00, calm, with full meters and no cause, no crossing, only the sandbar's own creatures, a new run seed and 1 island reached

#### Scenario: Drowned mid-crossing, then again
- **GIVEN** a 1-player run that ended when the rider drowned while the crossing still ran
- **WHEN** the player picks "Otra vez"
- **THEN** no crossing is left and the new run is on the sandbar

#### Scenario: The party again
- **GIVEN** a host and a client whose run ended on day 2 with a player removed
- **WHEN** the host picks "Otra vez" and then "Empezar viaje"
- **THEN** on both peers the run is on the sandbar on day 1 with full meters, no removed player, 1 island reached and the same new run seed, different from the old one

### Requirement: Rematch from a co-op summary
A co-op host's summary SHALL offer "Otra vez", with the focus, beside "Volver al inicio". It takes every player still connected to the lobby of a new run, with no one joining again (coop-networking "Rematch with the same party"). A client's summary shows the note "Esperando al anfitrión…" instead. A host alone gets the same "Otra vez" and a lobby with only themselves; a solo run keeps its own "Otra vez" ("Restart from the summary").

#### Scenario: The co-op buttons
- **GIVEN** a host and a client whose run has ended
- **WHEN** their summaries show
- **THEN** the host's offers "Otra vez", with the focus, beside "Volver al inicio", and the client's offers only "Volver al inicio" with the note "Esperando al anfitrión…"

#### Scenario: A host alone again
- **GIVEN** exactly 1 player hosting, with nobody joined, whose run has ended
- **WHEN** they pick "Otra vez"
- **THEN** the lobby shows with them alone and "Empezar viaje", on the port they already opened

### Requirement: Epilogue lines
Each ending card SHALL carry flag-gated one-liners as data without changing Ending selection: the galleguito line (`galleguito_a_bordo`, all five endings, the *Devuelto* variant for a returned party), the piling line (every landing ending, no condition), the almendrón line (`almendron_a_bordo`) and, in *Devuelto* only, the sunk-car line (`almendron_hundido`).

#### Scenario: Solo landing with the gull
- GIVEN a 1-player run that lands with `galleguito_a_bordo` set and no almendrón flag
- WHEN `solo` plays
- THEN its card shows the galleguito line and the piling line, and no almendrón line

#### Scenario: Solo returned after sinking the car
- GIVEN a 1-player run whose earlier capture sank the car (`almendron_a_bordo` and `almendron_hundido` set) and that ends in `devuelto`
- WHEN the card shows
- THEN it shows the galleguito Devuelto line (if `galleguito_a_bordo` is set) and the sunk-car line, and no piling line

### Requirement: Run summary heading
The run summary's heading SHALL follow the local player's own fate: "Llegaste" when this player left by a route and is alive, "Fin del viaje" when they died or were removed. In co-op each peer reads its own player's fate, so a party where some made it shows "Llegaste" to them and "Fin del viaje" to the others. Solo reads its one player.

#### Scenario: A solo arrival
- **GIVEN** a 1-player run whose player left the coast cay by raft
- **WHEN** the summary shows
- **THEN** its heading reads "Llegaste"

#### Scenario: A solo death
- **GIVEN** a 1-player run whose player died of thirst
- **WHEN** the summary shows
- **THEN** its heading reads "Fin del viaje"

#### Scenario: A split party
- **GIVEN** a host who left by raft and a client who drowned
- **WHEN** their summaries show
- **THEN** the host's reads "Llegaste" and the client's "Fin del viaje", and both list the same rows

### Requirement: Survivor one-liners
The survivor one-liners SHALL be content: one SURVIVOR_LINES dialogue (`survivor_one_liners.tres`) with one state per route id and an `other` state, each line in Spanish with an English translation that keeps the slang and a soft variant where it swears. A route with no lines uses `other`. Lines are picked as death one-liners are ("One-liner picked by the run seed"), counting survivors of the same route. Changing a line is a content edit.

#### Scenario: The content check
- **GIVEN** the shipped content
- **WHEN** the content is validated
- **THEN** there are no problems, the survivor lines have states `raft`, `binoculars_swim` and `other`, each with at least 2 lines, every line has Spanish and English of at most 120 characters, and every line that swears has a soft variant

#### Scenario: Two survivors on one raft
- **GIVEN** run seed 0 and a host and a client who both left by raft
- **WHEN** the summaries show
- **THEN** the first row's one-liner is `arrival_raft_1` and the second's `arrival_raft_2`, on both peers

#### Scenario: A route without lines
- **GIVEN** run seed 0 and a solo player who left by a route with no lines of its own
- **WHEN** the summary shows
- **THEN** their one-liner is `arrival_other_1`

### Requirement: No skipping the summary
For 0.8 s after the run summary shows, its buttons SHALL take no press from the keyboard, the gamepad or the mouse. The focus already sits on the first button, and presses made meanwhile are dropped, not kept for later. After that the buttons work as "Restart from the summary" says. Solo and co-op are the same.

#### Scenario: A held A button
- **GIVEN** a solo player, offline, holding the gamepad A button when they die
- **WHEN** the summary shows and they let go of A 0.3 s later
- **THEN** nothing is picked, the summary stays, and "Otra vez" keeps the focus

#### Scenario: After the delay
- **GIVEN** a solo summary shown 1 s ago
- **WHEN** the player presses Enter
- **THEN** a fresh solo run starts

### Requirement: The landing card
When the party lands at the end of the journey (`IslandTravel.journey_landed`, `landed`), each player who is alive SHALL see the landing card before the run summary: the cream paper card, centred on a dark screen, writes that player's libreta back one entry at a time under its day and mile, then a line written on land (the `landing` pool of 4, picked from the run seed; one of them says that arriving was the hard part and that now begins "la otra cola: la de los papeles"), then the answer to that run's promise (the `promise_kept` pool, the same position as the promise). Each entry stays for its reading time (1 s plus 1 s per 15 characters) before the next is written; a press (accept, interact or a click) writes the next at once, except in the first 0.5 s. After the last entry's reading time and 3 s more, or a press, the card ends and the summary shows with the heading "Llegaste: noventa millas", the libreta listed under the rows, and its 0.8 s press gate starting then. The longest libreta SHALL fit the card on the 640×360 screen. A player who is dead when the party lands sees no card: their summary shows their libreta unfinished. A release by capture from the last island is not a landing.

#### Scenario: Solo landing
- GIVEN a 1-player offline run on the journey's last island with a line for every island reached
- WHEN the player's final crossing ends
- THEN the landing card plays over the hidden summary, no summary button takes a press meanwhile, and when the card ends the summary shows under "Llegaste: noventa millas" with every island's line, the line on land and the promise's answer

#### Scenario: Solo landing leaves the line written on land
- GIVEN a 1-player offline run that lands
- WHEN the next run starts
- THEN the sandbar note shows the line written on land

#### Scenario: Dead teammate at the landing
- GIVEN a 2-player run in which one player died on island 4 and the other lands
- WHEN the run ends
- THEN the survivor sees the landing card, and the dead player's summary shows "Fin del viaje" with their libreta up to island 4 and no card (with 1 player this case cannot arise: a solo death ends the run before any landing)

### Requirement: The cross a run before left
When a run of exactly one player ends with that player's death, the profile (`user://perfil.cfg`) SHALL keep one cross: the id the island's layout was built from, the island's number in the run, the cell (none when they died at sea or in the water) and the id of the epitaph. It holds no name, no cause of death and no count, and it replaces any cross kept before. In a later run, when the host's party reaches the island with that layout id and number, the cross SHALL stand there on every peer: on its cell if that is walkable land on this island, else beside the shore's rite point, else on the first landing cell. Reading it and putting the note away writes one line from its own pool in the reader's libreta, and on the peer whose profile held it the profile lets it go, so it waits for one run only. A profile with no cross, a missing file or a broken one stands nothing. Tests never touch the real profile.

#### Scenario: A solo death is kept
- **GIVEN** one offline player on the coast cay, island 2, standing on a sand cell
- **WHEN** they die
- **THEN** the profile holds a cross for `coast_cay`, island 2, that cell and an epitaph id of the pool, and nothing in the file is a name, a cause or a count

#### Scenario: It waits on its island
- **GIVEN** that profile and a new solo run
- **WHEN** the player stands on the sandbar, then reaches the coast cay
- **THEN** the sandbar has no cross and the coast cay has one on that cell, with nothing sent

#### Scenario: Reading it lets it go
- **GIVEN** the player beside that cross
- **WHEN** they read it and put the note away
- **THEN** la libreta has one more line from the pool for a cross found, a second reading writes nothing, and the profile holds no cross

#### Scenario: A death in the water waits by the shore
- **GIVEN** one offline player who died in the water off island 2
- **WHEN** the next run reaches that island
- **THEN** a cross stands beside the shore's rite point

### Requirement: Practice in a run
Each player SHALL have a level in Pesca, Construcción, Medicina and Navegación that grows with use during one run. Levels follow an XP table in `practica_tuning.tres` (10, 30, 60, 100, 150 XP for levels 1 to 5). A skill of the player's background SHALL start at level 1 and stop at 5; any other SHALL start at 0 and stop at 3, and XP SHALL NOT pass the cap's XP. Nothing is kept between runs. Solo: the same for one offline player.

#### Scenario: A Mecánico and his cap
- **GIVEN** a player whose background is Mecánico at the start of a run
- **WHEN** their levels are read, and again after far more building and fishing practice than the table holds
- **THEN** Construcción is 1 and Pesca 0 at the start, and Construcción 5 and Pesca 3 at the end

#### Scenario: No background
- **GIVEN** a body with no background set
- **WHEN** its levels are read
- **THEN** all four are 0 and each stops at 3

### Requirement: Practice events
The host SHALL add XP where the action completes, to the player who completed it. Construcción: a bench or ground craft 3, a vessel built 10, a mend or fitting 5. Pesca: a cast that brings fish up 4, a fish landed on the stern line 6, la nasa's catch collected 6, a lobster harvested from its trap 3. Medicina: a medicine used 5, standing somebody up 15. Navegación: a crossing finished alive 8, plus 3 per whole minute. Solo: the same.

#### Scenario: Solo, bench crafts earn a level
- **GIVEN** one offline Pescador in a run at the workbench with Construcción 0
- **WHEN** they finish 4 bench crafts
- **THEN** Construcción is 1 after the fourth and not before

#### Scenario: Unfinished work teaches nothing
- **GIVEN** a player half way through a bench craft
- **WHEN** they walk away
- **THEN** their Construcción XP is unchanged

#### Scenario: Solo, a crossing
- **GIVEN** one offline player on a raft crossing 65 s long
- **WHEN** it ends with them alive
- **THEN** they have 11 Navegación XP and Navegación 1; a rider who is dead at the end has none

#### Scenario: A lobster off the sand
- **GIVEN** a lobster lying loose and another still in its trap
- **WHEN** a player takes each
- **THEN** only the one harvested from the trap gives Pesca XP

### Requirement: What a level gives
Each level SHALL give a modest, data-set share: Construcción 7% faster bench, build and mend work, multiplied with the recipe's background multiplier and the oficio's work factor (a Mecánico: 2.14 times at level 1, 2.70 at level 5); Pesca 8% shorter net cast and 8% better odds for bait that player puts in la nasa; Medicina 8% more health from an item tagged medicine; Navegación divides the energy lost when thrown into the water on a crossing by 1 + 8%. Solo: the same.

#### Scenario: Solo, the next craft is shorter
- **GIVEN** one offline player who has just reached Construcción 1
- **WHEN** they start a 10 s bench recipe
- **THEN** it takes 10 / 1.07 s

#### Scenario: Medicine in practised hands
- **GIVEN** a player with Medicina 1 at 50 health
- **WHEN** they use aloe, which gives 5 health
- **THEN** their health is 55.4 and the item's file is unchanged

#### Scenario: A fall at sea
- **GIVEN** a rider with Navegación 1 and 100 energy
- **WHEN** they are thrown into the water
- **THEN** they lose 10 / 1.08 energy

### Requirement: Practice is the host's
XP and levels SHALL live on the host. The host SHALL send each player's XP to every other peer when it changes and to a peer that joins, so every peer holds the same levels. No message SHALL let a client report XP: practice asked of a client's copy changes nothing. A peer SHALL drop a state that is malformed or holds XP no table allows. Solo: one offline peer is the host and nothing is sent.

#### Scenario: A client hears the levels
- **GIVEN** a host who is a Mecánico and a client who is a Médico
- **WHEN** the host's player finishes enough crafts for Construcción 2
- **THEN** the client's copy of the host's player reads Construcción 2 and its own Medicina 1

#### Scenario: A client cannot grant itself XP
- **GIVEN** a client in a run
- **WHEN** its own copy is asked to practise
- **THEN** nothing changes on the client or on the host

#### Scenario: A late joiner
- **GIVEN** a run under way where the host's player has Medicina 1
- **WHEN** a third player joins
- **THEN** the joiner holds the same XP for both players as the host

### Requirement: Practice feedback
The player who gains a level SHALL read one line on the HUD's notice row for 4 s, on their own peer only: "Le vas cogiendo la vuelta: <skill> <level>", or at their last level "Ya eres un bárbaro: <skill> <level>", with the skill in standard menu Spanish. A starting level and the state a joiner receives show no line. The run menu SHALL show one row with the local player's four levels, at most 240 px wide. Solo: the same.

#### Scenario: Solo, the line and the row
- **GIVEN** one offline Pescador who reaches Construcción 1
- **WHEN** the HUD is read and the run menu opened
- **THEN** the notice row reads "Le vas cogiendo la vuelta: Construcción 1" and the menu's row "Pes 1 · Con 1 · Med 0 · Nav 0"

#### Scenario: Somebody else's level
- **GIVEN** a host and a client
- **WHEN** the host's player gains a level
- **THEN** the client's notice row shows no line for it

### Requirement: The ending scene
A run that lands or ends as `devuelto` SHALL get its ending by the design's order (devuelto, then solo for one survivor, then los que llegamos). Its handwritten scene, an ENDING dialogue file whose first line is the title, SHALL open the landing card before the libreta. For `devuelto` the scene SHALL be the whole card, under the heading "Devuelto". A player dead at a landing SHALL see no card.

#### Scenario: A lone balsero lands
- **GIVEN** one offline player whose final crossing ends with them alive
- **WHEN** the summary shows
- **THEN** the card opens on "Solo." before the libreta is read back

### Requirement: Devuelto at sea
When the cutter rams the whole party on the final crossing, the capture router SHALL end the run as `devuelto` on every peer through the session's CaptureScene. La captura SHALL not play, the run SHALL count as a loss, and it SHALL count as a capture toward the Pluma de galleguito. A capture on the last island SHALL still play La captura.

#### Scenario: A lone balsero in the last beam
- **GIVEN** one offline player standing aboard during the cutter's last pass
- **WHEN** the cutter rams the raft
- **THEN** the run ends as `devuelto`, with no scene of La captura, and the profile counts a capture

### Requirement: Companions in the ending
At the run's end every peer SHALL know each companion met as arrived, died, left behind, or still with a party that never landed. A companion who reached land counts as a survivor beside the living players. *Todos* SHALL play when there are two or more survivors, at least one companion was met and none was lost. *Solo* still comes first for one survivor. The summary SHALL count arrived companions as saved and every other met companion as lost. A slot line in an ending scene SHALL become the lines of each companion whose ending role fills that slot in that ending for its fate, and nothing when none does: Papo arrived is last off the boat in *Todos*, and Papo lost puts his flask on the empty chair in *Los que llegamos*.

#### Scenario: A lone balsero brings Papo ashore
- **GIVEN** one offline player who lands with Papo
- **WHEN** the ending is picked
- **THEN** it is *Todos*, with Papo's line on the beach, and the summary counts one companion saved

#### Scenario: Papo died
- **GIVEN** two players who land after Papo died of thirst
- **WHEN** the ending is picked
- **THEN** it is *Los que llegamos*, and after "Sobra una silla" comes his flask on the empty chair

#### Scenario: Alone after losing him
- **GIVEN** one offline player who lands after Papo died
- **WHEN** the ending is picked
- **THEN** it is *Solo*, and the summary counts one companion lost

### Requirement: Dayana in the ending
*Todos* SHALL carry a `phone` slot after the head count. Dayana arrived SHALL fill it: on the pier she borrows a phone and calls everyone's family. Dayana lost SHALL fill the empty chair of *Los que llegamos* with her rag and aloe. With no companion filling it, the slot SHALL add no page.

#### Scenario: A lone balsero brings Dayana ashore
- **GIVEN** one offline player who lands with Dayana
- **WHEN** the ending is picked
- **THEN** it is *Todos*, and after "Esta vez la cuenta da" she calls the families

#### Scenario: Dayana died
- **GIVEN** two players who land after Dayana died
- **WHEN** the ending is picked
- **THEN** it is *Los que llegamos*, and her rag and aloe lie on the empty chair

### Requirement: El Chino in the ending
*Todos* SHALL end with a `credits` slot. El Chino arrived SHALL fill it with his narration, so the scene's last words are his. El Chino lost SHALL fill the empty chair of *Los que llegamos* with his unused internet card. With no companion filling it, the slot SHALL add no page.

#### Scenario: A lone balsero brings El Chino ashore
- **GIVEN** one offline player who lands with El Chino
- **WHEN** the ending is picked
- **THEN** it is *Todos*, and its last page is his "Fin de la transmisión"

#### Scenario: Everyone ashore
- **GIVEN** a party that lands with Papo, Dayana and El Chino
- **WHEN** *Todos* plays
- **THEN** Papo is on the beach, Dayana calls the families after the count, and El Chino has the last word

### Requirement: Identified plants are kept
When a run ends, however it ends, every peer SHALL add every plant its party identified to its own profile, and keep it for good. When a player's body appears in the next run, the profile's plants go to the host with the rest of what the profile carries; the host identifies every one that names an unknown plant, for the whole party, without saying it. The same with exactly 1 player, offline.

#### Scenario: Solo, what was learned stays learned
- **GIVEN** one offline player who identified the manchineel and died on island 2
- **WHEN** their next run starts
- **THEN** the manchineel shows as "Manzanillo" from the first moment

#### Scenario: A client's plants reach the party
- **GIVEN** a client whose profile knows noni, and a host whose profile knows nothing
- **WHEN** the client's player appears
- **THEN** noni is identified for both

### Requirement: Yunior's empty chair
When Yunior is lost in a run that ends in Los que llegamos, the ending picture SHALL set his empty chair with his cracked phone: dead when his charger errand was not done, lit beside its small solar panel when it was, the same as the line the scene reads. A chair role whose conditions do not hold against the run's flags SHALL leave nothing on the chair. Drawing only.

#### Scenario: Solo, landed with Papo, Yunior lost
- **GIVEN** one offline player who landed with Papo while Yunior died
- **WHEN** the ending is Los que llegamos and its picture is drawn
- **THEN** one empty chair is set, and it holds the charged phone if his charger errand was done, the dead phone otherwise, matching the scene's chair line

#### Scenario: A gated chair role
- **WHEN** a lost companion's only chair role names an icon and a flag the run did not set
- **THEN** its chair stands bare
