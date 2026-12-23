# endings-progression

## Purpose
Run structure, chain branching, endings and between-run keepsakes.

## Requirements

### Requirement: Run structure
A run SHALL be 6 islands: sandbar, coast, then 3 from the mid/far chains with branching, then the final approach. The run seed determines the branch graph; players choose at branch points when two routes lead to different chains. los-rumbos: the graph is the journey's stops as pools (journey "The journey's data"): the run seed deals what each stop offers, a stop offered more than one island is a fork, and the party's heading there (journey "The heading at a fork"), set at the island's arrow post, picks the path; every path through one journey has the same number of islands, miles and stages, so the ramp is the island's index whichever island a fork takes. Shipped: 6 islands on every path (a fork changes which island a stop is, never how many). The secret cay (secret-cay) is an optional off-graph detour, at most once per run: it is not one of the 6 islands, takes no island index and is no branch, and after it the party goes on to the island it was heading for. A 1-player run counts the same way. (Changes docs/GAME_DESIGN.md §2 "Run length" and the run length in docs/ISLANDS.md.)

#### Scenario: Run length
- GIVEN a new run seed
- WHEN the branch graph is generated
- THEN every path through it is sandbar, coast, 3 islands from the mid/far chains, then the final approach (6 islands)

#### Scenario: The detour is not an island
- GIVEN a 1-player run that leaves island 4 for the secret cay and leaves the cay for the island it was heading to
- WHEN the run's islands are counted
- THEN the cay is not among them, the island after the cay is island 5, and the path is still 6 islands

#### Scenario: The party picks the path
- GIVEN a 1-player run, offline, on the island before a fork that offers two islands
- WHEN the player sets the heading to the second offer at the arrow post and crosses
- THEN the second offer loads at the fork's index, with that index's mile and ramp stage

### Requirement: Ending selection
When a run ends on land, by `devuelto` or by the party staying with the family on the storm key, the game SHALL select an ending from flags in priority order: `devuelto` (whole party captured on the final crossing) → `se_quedaron` (the whole living party chose to stay, "Los que se quedan") → `el_nino` (a companion whose NPC names El Niño as its arrival ending, Yunior, arrived) → `solo` (exactly one survivor, any party size) → `todos` (at least one companion met; all met companions and NPC allies alive; no player dead or gone) → `los_que_llegamos` (any other outcome). Survivors are the players and companions who reach land. A player who died or left the party is a loss. Each ending has a handwritten scene with slots filled by who is present, by the vessel the party landed in, and by whether anyone was lost.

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

#### Scenario: Drowned teammates are not "Todos"
- GIVEN a 4-player run in which 3 players drowned and Papo arrived with the last player
- WHEN they reach land
- THEN there are 2 survivors and the `los_que_llegamos` ending plays, with the empty chair

#### Scenario: The kid comes first
- **GIVEN** a 1-player run that lands with Yunior and Papo, after Dayana died
- **WHEN** the ending is picked
- **THEN** it is `el_nino`, not `todos` or `los_que_llegamos`

#### Scenario: Staying comes before the kid
- **GIVEN** a 1-player run with Yunior along whose player sits in the family's chair
- **WHEN** the ending is picked
- **THEN** it is `se_quedaron`, not `el_nino`

### Requirement: Keepsakes
Keepsakes SHALL be KeepsakeData item files. They SHALL open on this install's lifetime record in `user://perfil.cfg` at a run's end (first run finished, a shark killed, three raft crossings finished alive, getting up after going down, a coast guard capture, a landing, the storm key reached, Yusnavy ashore on a landing, a landing as a Músico), be chosen on the Recuerdos page of the title screen (at most 2, opened ones only), and ride in the bag from the run's start. In co-op each player brings their own: the client sends its choice and the host keeps keepsake files only, at most 2, no repeats, once a run. Every unlock SHALL be earnable by exactly one player offline.

#### Scenario: Choosing keepsakes
- GIVEN a profile with three opened keepsakes
- WHEN the player presses a third one on the Recuerdos page after choosing two
- THEN it is not chosen and the page says to put one back first

#### Scenario: First run opens the photo
- GIVEN a new profile and exactly one player offline
- WHEN the run ends
- THEN Foto de la familia is opened and the summary names it

#### Scenario: Solo keepsakes ride along
- GIVEN exactly one player offline with Foto de la familia and Medalla de la Caridad chosen
- WHEN the run starts
- THEN both are in the bag, Ánimo falls 30% slower, and the first time health reaches 0 the player stands up instead

#### Scenario: What a landing opens
- **GIVEN** exactly one player offline, a Músico, whose run lands with Yusnavy aboard alive
- **WHEN** the run ends
- **THEN** *Pelota firmada* and *Casete de son* are opened and the summary names them; the same run lost at sea opens neither

#### Scenario: The storm key opens the piece of map
- **GIVEN** a profile without *Pedazo de mapa*
- **WHEN** a run that reached the storm key ends, however it ends
- **THEN** *Pedazo de mapa* is opened

### Requirement: Difficulty baseline
Run 1 SHALL use full difficulty: no drain reductions, full patrol rate, no tutorial beyond the intro.

#### Scenario: First run
- GIVEN a new profile
- WHEN run 1 starts
- THEN meters drain at full rate, patrols run at full rate, and no tutorial plays after the intro

### Requirement: Experiencia levels (world easing)
Each lost run (every player dead, or returned) SHALL add one Experiencia level (max 8), persisted in the install's profile (`user://perfil.cfg`, section `experiencia`). Per level the world SHALL apply: thirst and hunger drain ×0.97 (compounding, min ×0.76), patrol period +10 s, downed timer and solo last stand +5 s, and on every island of the journey a quarter more of the island's own driftwood and coconuts. The share is of what the island lays of each for this party at its stage: its pick-ups by their own count, its palms by theirs, rounded to the nearest unit. An island that lays none of an item gets none of it, so the late islands stay thinner than the early ones at every level (sin-regalo; it was one driftwood and one coconut per island, flat). A landing SHALL subtract 2 levels (min 0). Abandoning a run from the menu changes nothing. In co-op the host's level applies to the world and to every player's downed timer, because a client's profile is its own file and the host never trusts a client-reported value; the host sends the level to joiners in the world state. The secret cay is not an island for the per-island driftwood and coconuts: its contents never grow with levels, solo or co-op. The summary SHALL show the new level, the old one and the level's line. The Recuerdos page SHALL show, under the level and its line, what the level eases in the tuning's numbers (the drains, the islands' share, the patrol's and the downed seconds) and how a run moves it (a loss adds one level, a landing takes two). Every number is data (`experiencia_tuning.tres`). (Changes docs/GAME_DESIGN.md §14 "Difficulty and carry-over".)

#### Scenario: Fourth run
- GIVEN three lost runs and no landing
- WHEN a new run starts
- THEN thirst and hunger drain at ×0.913, patrols loop 30 s longer, the downed timer is 15 s longer, and each island of the journey holds 3/4 more of its own driftwood and coconuts, rounded: a lone player's sandbar holds 14 driftwood (8 at level 0) and 12 coconuts (7)

#### Scenario: The late islands stay thin
- GIVEN a 1-player run at Experiencia level 8
- WHEN island 6 is laid with 1 coconut at level 0
- THEN it holds 3 coconuts, three times its own, and fewer than island 3

#### Scenario: A party grows by its own stock
- GIVEN a 4-player run at Experiencia level 8 whose sandbar lays 28 coconuts at level 0
- WHEN the sandbar is laid
- THEN its palms hold 84 coconuts

#### Scenario: The page says what the level does
- GIVEN a profile at Experiencia level 3
- WHEN the Recuerdos page opens
- THEN under "Experiencia 3 de 8" and its line it reads "Sed y hambre −9%, coco y madera +75% por isla", the patrol's 30 s and the downed 15 s, and "Perder sube un nivel; llegar baja dos niveles."

#### Scenario: A landing tightens the world
- GIVEN a profile at level 5
- WHEN the party lands
- THEN the profile is at level 3 and the summary says "Nivel 3 (era 5)"

#### Scenario: No bonus on the cay
- GIVEN a 1-player run at Experiencia level 8
- WHEN the party lands on the secret cay
- THEN it holds its listed coconuts and driftwood, with no extra driftwood or coconut

#### Scenario: Solo
- GIVEN exactly one player offline whose profile is at level 3
- WHEN the run starts
- THEN the run plays at level 3, and a lost run leaves the profile at level 4

### Requirement: Experiencia carry-over
At a run's end each peer SHALL keep in its profile (`user://perfil.cfg`): per skill that grows with use, 50% of the XP its player earned that run (rounded down) after a loss and 100% after a landing, added to what was carried, never past level 3; and every recipe a run taught (not a loan) that names no background. A background's own recipe a run taught (Ramón's salting, the page's caulking) SHALL last that run only, and the host SHALL pass over one that a profile still lists. The next run's player SHALL start with the carried XP (clamped by the host to level 3 and the skill's cap) and know the kept recipes. Plants identified, escape routes, NPC trust and map knowledge are not carried yet. No map knowledge, route or hiding spot from the secret cay or its pieces (secret-cay) is ever carried, solo or co-op. (Changes docs/GAME_DESIGN.md §14 "Difficulty and carry-over".)

#### Scenario: A lost run keeps half
- GIVEN exactly one player offline, a Pescador, who earned 30 Construcción XP and 6 Pesca XP past his start
- WHEN the run is lost
- THEN the profile carries 15 Construcción XP and 3 Pesca XP, and the next run starts with Construcción 15 and Pesca 10 (his own start)

#### Scenario: Carried XP stops at level 3
- GIVEN a profile carrying 500 Pesca XP
- WHEN the next run starts
- THEN Pesca starts at 60 XP (level 3), and practice that run goes past it

#### Scenario: A taught recipe stays
- GIVEN a run that taught the player raft_amarre
- WHEN the next run starts
- THEN the player knows raft_amarre

#### Scenario: An oficio's recipe stays with the oficio
- GIVEN exactly one player offline, a Pescador, whom the run taught raft_calafateo (the Mecánico's)
- WHEN the run is lost and the next run starts
- THEN the profile does not list raft_calafateo and the Pescador cannot make it

#### Scenario: The cay leaves no trace
- GIVEN a 1-player run that found both pieces, visited the secret cay, left it by raft and died on island 5
- WHEN the next run starts
- THEN the profile holds no map knowledge, route or hiding spot from the cay or the pieces

### Requirement: Experiencia points
Each island a run reached (the sandbar counts) SHALL bank 1 Experiencia point in the install's profile (max 12 banked). On the Recuerdos page the player SHALL buy ranks of boosts from `puntos_tuning.tres` (downed seconds, a thirst factor, an item to start with), which stay until given back for their points. The host SHALL apply each player's ranks once a run, keeping known boosts at most their top rank. In co-op each player spends their own. The run summary SHALL name the points a run banked, say when the bank holds no more, and say nothing of points once every boost is bought. The secret cay is not an island reached and grants no point, solo or co-op. (Changes docs/GAME_DESIGN.md §14 "Difficulty and carry-over".)

#### Scenario: Bank cap
- GIVEN a player with 9 banked points
- WHEN a run that reached 6 islands ends
- THEN the player has 12 banked points

#### Scenario: Buying a boost
- GIVEN 4 banked points
- WHEN the player buys a rank of Soga on the Recuerdos page
- THEN 2 points remain and the next run starts with 1 rope

#### Scenario: Solo boosts
- GIVEN exactly one player offline who bought 2 ranks of Aguante at Experiencia level 1
- WHEN the run starts
- THEN the downed timer and a solo last stand are 25 s longer

#### Scenario: The detour pays nothing
- GIVEN a 1-player run that visited the secret cay between islands 3 and 4 and ended on island 4
- WHEN the run ends
- THEN it banks 4 points: the cay is not an island reached

#### Scenario: Nothing left to buy
- **GIVEN** exactly one player offline who owns every rank of every boost
- **WHEN** a run ends
- **THEN** the summary has no line about points

### Requirement: NPC memory
Everybody a player can talk to on the way SHALL remember them (`remembers_across_runs`), except the drowned man, the smugglers and Teniente Delgado: they SHALL greet a player who met them in an earlier finished run with other lines than a stranger's, everyone but Rodríguez in at least two ways that take turns as "Nobody starts over" says. Ramón, Caridad, Fefa, Mirta, Tito, El Loco and Rodríguez SHALL have a further set from the fourth such run on. The profile SHALL count the runs in which its player met each of them, once a run; for Rodríguez, being questioned by him is meeting him. The counts SHALL reach the host with the player's keepsakes, checked there, and each player SHALL be greeted by their own past; Rodríguez opens so when anyone he holds is known to him. A greeting that answers this run or its place (a trip shared, the photo in hand, the hurricane, a colleague, the stolen dinghy, a second capture, the mangrove, the dark lighthouse, the freighter) SHALL come first. A known face's greeting SHALL still say what a player needs to know there, in every one of its ways, and none SHALL say where they met before, what was traded or how an earlier run ended. It changes words only: no price, favour or trust. In v3 the AI context of an important NPC SHALL include `returning: true` for such a player.

#### Scenario: Returning player
- **GIVEN** a 1-player offline profile whose last run talked to Ramón twice
- **WHEN** the next run's player first talks to him
- **THEN** he greets them as a face he knows, and the profile counted one run

#### Scenario: A party with one veteran
- **GIVEN** a client who has met Ramón in two runs and a host who never has
- **WHEN** each first talks to him
- **THEN** the client is greeted as a known face and the host as a stranger

#### Scenario: What happened this run
- **GIVEN** a player he has met in five runs, who left the sandbar in his boat this run
- **WHEN** they first talk to him on the reef
- **THEN** he speaks of the trip

#### Scenario: Caught in another run
- **GIVEN** a lone player Rodríguez questioned in an earlier run
- **WHEN** he first catches them in this one
- **THEN** he opens with the face he has on a planilla, in the singular

#### Scenario: A third and a fourth meeting
- **GIVEN** exactly one player offline who met Yoyo in each of three finished runs
- **WHEN** they first talk to him in the next one
- **THEN** he greets them with other words than in the run before, and still says that the tow costs three parts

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
The run summary SHALL show one row per player: the name and fate, then a Cuban one-liner (for a player who died, the one for their cause, survival-meters "Cause ids" or `removed`; for a survivor, the one for the route they left by, "Survivor one-liners"), then, for a death, one tip line on what to do next time ("What to do next time"), hidden when there is none. Each row's entry SHALL carry the cause as the field `cause`, empty for a survivor, whose row shows the route they left by. Solo shows the one row; co-op shows living players in peer order, then removed players in removal order.

#### Scenario: A solo death by thirst
- **GIVEN** a 1-player run with run seed 0
- **WHEN** the player dies of thirst and the summary shows
- **THEN** the one row reads "Balsero: Murió (sed)", its entry's `cause` is `thirst`, its one-liner is line `death_thirst_1` and its tip line reads "Pa' que no te pase otra vez: " and the first tip of `thirst`

#### Scenario: Every player's fate in co-op
- **GIVEN** a run with run seed 0 in which Balsero died of thirst, a reef shark killed Dayana while she was downed, and Papo was removed after a disconnect
- **WHEN** the summary shows
- **THEN** the rows read "Balsero: Murió (sed)", "Dayana: Murió (Tiburón de arrecife)" and "Papo: Murió (desconexión)", in that order, with the one-liners `death_thirst_1`, `death_reef_shark_1` and `death_removed_1`

#### Scenario: A survivor
- **GIVEN** a 1-player run with run seed 0 whose player left the coast cay by raft
- **WHEN** the summary shows
- **THEN** their row reads "Balsero: Sobrevivió (se fue en: Balsa)", their `cause` is empty and their one-liner is line `arrival_raft_1`

### Requirement: Death one-liners
The death one-liners SHALL be content: one DEATH_LINES dialogue, `game/resources/dialogue/death_one_liners.tres`, with one state per cause id: every fixed cause id has at least 2 lines of its own, and so do the creatures that kill most (`reef_shark`, `land_crab`, `raid_crab`, `perro_jibaro`, `morena`, `el_viejo`, `cocodrilo`, `boa`, `alacran`, `el_tigre`, `cornuda`, `tiburon_toro`, `serpiente`), each in Spanish with an English translation that keeps the slang, and a soft variant where it swears. Any other creature reads the lines of the state `creature`, so a named death never reads the `other` lines. A cause that is neither uses the `other` lines. Changing a line is a content edit. Solo and co-op read the same lines.

#### Scenario: The content check
- **GIVEN** the shipped content
- **WHEN** the content is validated
- **THEN** there are no problems, the lines split by cause as the tests pin them, every line has Spanish and English of at most 120 characters, and every line that swears has a soft variant

#### Scenario: A creature without lines
- **GIVEN** a cause `barracuda` with no lines of its own and run seed 0
- **WHEN** its one-liner is picked
- **THEN** it is `death_other_1`

#### Scenario: A rock has its own line
- **GIVEN** a solo run with run seed 0 whose player died of `rock`
- **WHEN** the summary is made
- **THEN** the row reads "las piedras" and its one-liner is `death_rock_1`

#### Scenario: A named creature without lines
- **GIVEN** a cause `raya`, a creature of the game with no lines of its own
- **WHEN** its one-liner is picked
- **THEN** it is one of the `creature` lines, not one of `other`'s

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
Each ending card SHALL carry flag-gated one-liners as data without changing Ending selection: the galleguito line (`galleguito_a_bordo`, all five endings, the *Devuelto* variant for a returned party), the piling line (every landing ending, no condition), the almendrón line (`almendron_a_bordo`; in *Devuelto* only while the car was not sunk) and, in *Devuelto* only, the sunk-car line (`almendron_hundido`). They SHALL come before the pages a companion owns at a scene's end: Yusnavy's inning, El Chino's credits and Marisol's baby in *Todos*, Tania's last wall, and Yunior's own last words in *El Niño*; in *Devuelto* before the last line. Every scene SHALL have a `credits` slot after its epilogue lines and before those pages.

#### Scenario: Solo landing with the gull
- GIVEN a 1-player run that lands with `galleguito_a_bordo` set and no almendrón flag
- WHEN `solo` plays
- THEN its card shows the galleguito line and the piling line, and no almendrón line

#### Scenario: Solo returned after sinking the car
- GIVEN a 1-player run whose earlier capture sank the car (`almendron_a_bordo` and `almendron_hundido` set) and that ends in `devuelto`
- WHEN the card shows
- THEN it shows the galleguito Devuelto line (if `galleguito_a_bordo` is set) and the sunk-car line, and no piling line

#### Scenario: El Chino keeps the last word
- **GIVEN** one offline player who lands with El Chino, with `galleguito_a_bordo` set
- **WHEN** *Todos* plays
- **THEN** the piling and galleguito lines come before his narration, and his "Fin de la transmisión" is still the last page

#### Scenario: Yusnavy's inning still ends the game
- **GIVEN** one offline player who lands with Yusnavy and nobody to narrate the credits
- **WHEN** *Todos* plays
- **THEN** the piling line comes before his two lines, and "Fin del noveno, compadre. Ganamos. Ganamos por una." is the last page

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
The survivor one-liners SHALL be content: one SURVIVOR_LINES dialogue (`survivor_one_liners.tres`) with one state per route id and an `other` state, each line in Spanish with an English translation that keeps the slang and a soft variant where it swears. Every shipped route SHALL have its own state; a route added without lines uses `other`. Lines are picked as death one-liners are ("One-liner picked by the run seed"), counting survivors of the same route. Changing a line is a content edit.

#### Scenario: The content check
- **GIVEN** the shipped content
- **WHEN** the content is validated
- **THEN** there are no problems, the survivor lines have a state for each shipped route and `other`, each with at least 2 lines, every line has Spanish and English of at most 120 characters, and every line that swears has a soft variant

#### Scenario: Two survivors on one raft
- **GIVEN** run seed 0 and a host and a client who both left by raft
- **WHEN** the summaries show
- **THEN** the first row's one-liner is `arrival_raft_1` and the second's `arrival_raft_2`, on both peers

#### Scenario: A route without lines
- **GIVEN** run seed 0 and a solo player who left by a route with no lines of its own
- **WHEN** the summary shows
- **THEN** their one-liner is `arrival_other_1`

#### Scenario: In on the dolphins
- **GIVEN** a solo player who left the last island with the dolphins
- **WHEN** the summary shows
- **THEN** their one-liner is one of the dolphins' own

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
Each player SHALL have a level in Pesca, Construcción, Medicina and Navegación that grows with use during one run. Levels follow an XP table in `practica_tuning.tres` (10, 30, 60, 100, 150 XP for levels 1 to 5). A skill of the player's background SHALL start at level 1 and stop at 5; any other SHALL start at 0 and stop at 3, unless a lesson made it one of the player's own for the rest of the run ("A skill taught by a lesson"), and XP SHALL NOT pass the cap's XP. Nothing is kept between runs. Solo: the same for one offline player.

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
The player who gains a level SHALL read one line on the HUD's notice row for 5 s, on their own peer only: "Le vas cogiendo la vuelta: <skill> <level>", or at their last level "Ya eres un bárbaro: <skill> <level>", with the skill in standard menu Spanish, and after it what the levels give now, worked out from the numbers the game uses: how much faster they fish or work, how much more their remedies heal, that falling overboard tires them less, or, from the level that holds the course, that the Gulf Stream no longer pushes them off it. It SHALL fit the notice's two rows at both letter sizes in both languages. A starting level and the state a joiner receives show no line. The run menu SHALL show one row with the local player's four levels, at most 240 px wide. Solo: the same.

#### Scenario: Solo, the line and the row
- **GIVEN** one offline Pescador who reaches Construcción 1
- **WHEN** the HUD is read and the run menu opened
- **THEN** the notice row reads "Le vas cogiendo la vuelta: Construcción 1. Trabajas un 7% más rápido." and the menu's row "Pes 1 · Con 1 · Med 0 · Nav 0"

#### Scenario: Somebody else's level
- **GIVEN** a host and a client
- **WHEN** the host's player gains a level
- **THEN** the client's notice row shows no line for it

#### Scenario: Navigation holds the course
- **GIVEN** one offline player with Navegación 1
- **WHEN** they reach Navegación 2
- **THEN** the notice says the Gulf Stream no longer pushes them off course

### Requirement: The ending scene
A run that lands or ends as `devuelto` SHALL get its ending by the design's order (devuelto, el niño, solo for one survivor, todos, los que llegamos). Its handwritten scene, an ENDING dialogue file whose first line is the title, SHALL open the landing card before the libreta, written over the ending's picture when it has one ("The ending's picture"). For `devuelto` the scene SHALL be the whole card, under the heading "Devuelto". A player dead at a landing SHALL see no card. A scene line that names conditions SHALL show only when they hold against the run's flags at its end (a flag set, a quest done, all of, any of, each one negated or not); a line with none always shows.

#### Scenario: A lone balsero lands
- **GIVEN** one offline player whose final crossing ends with them alive
- **WHEN** the summary shows
- **THEN** the card opens on "Solo." before the libreta is read back

#### Scenario: A line that waits for a flag
- **GIVEN** a scene line that shows only while `almendron_a_bordo` is set
- **WHEN** one offline player lands after crossing in the almendrón, and another lands having never used it
- **THEN** the first card shows the line and the second does not

### Requirement: Devuelto at sea
When the cutter rams the whole party on the final crossing, the capture router SHALL end the run as `devuelto` on every peer through the session's CaptureScene. La captura SHALL not play, the run SHALL count as a loss, and it SHALL count as a capture toward the Pluma de galleguito. A capture on the last island SHALL still play La captura. No peer SHALL land the party while the router's word is on its way: every peer SHALL read a rammed final crossing from the crossing's result, where every living rider is a captive, and SHALL keep the run open for `devuelto` when that leaves nobody in the run free. A ram that leaves a teammate free (one who already crossed, or one still on the island) is no whole-party capture.

#### Scenario: A lone balsero in the last beam
- **GIVEN** one offline player standing aboard during the cutter's last pass
- **WHEN** the cutter rams the raft
- **THEN** the run ends as `devuelto`, with no scene of La captura, and the profile counts a capture

#### Scenario: A client never lands a rammed party
- **GIVEN** a host and a client riding the final crossing, the client not yet told of its capture
- **WHEN** the cutter rams the raft and the crossing ends on both peers
- **THEN** the client keeps the run open and never lands, and the run ends as `devuelto` on both peers

#### Scenario: A teammate free on the far shore
- **GIVEN** a client who crossed first and waits, free, on the far shore of the last island
- **WHEN** the cutter rams the host's raft on the final crossing
- **THEN** no `devuelto` comes, and both peers land

### Requirement: Companions in the ending
At the run's end every peer SHALL know each companion met as arrived, died, left behind, or still with a party that never landed. A companion who reached land counts as a survivor beside the living players. *Todos* SHALL play when there are two or more survivors, at least one companion was met, none was lost and no player died or left. *Solo* still comes first for one survivor. The summary SHALL count arrived companions as saved and every other met companion as lost. A slot line in an ending scene SHALL become the lines of each companion whose ending role fills that slot in that ending for its fate, and nothing when none does: Papo arrived is last off the boat in *Todos*, and Papo lost puts his flask on the empty chair in *Los que llegamos*. A role that names conditions SHALL fill only while they hold against the run's flags. An NPC that never joined the party SHALL fill a role only when the role is for any end state and names conditions that hold (Caridad's lamp); NPCs fill a slot in id order.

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

#### Scenario: Someone never met, remembered by a flag
- **GIVEN** an NPC who never joined, with a role in the `credits` slot of every ending for any end state that needs the run flag `caridad_lamp`
- **WHEN** one offline player lands with the flag set, and another lands without it
- **THEN** the first card carries the NPC's credit line and the second does not

#### Scenario: A met companion with no role for its fate
- **GIVEN** one offline player who lands with Papo and an NPC role for any end state with no conditions
- **WHEN** the ending is picked
- **THEN** the NPC who never joined adds nothing, and Papo's own line still shows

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

### Requirement: The ending names the vessel
Each landing ending (*Todos*, *Los que llegamos*, *Solo*) SHALL say the vessel the party landed in: a `vessel` slot in its scene becomes the scene's line for that vessel kind (raft, boat, turtle, swimmers, the dolphin pod), or a line that names no vessel when the kind has no line or no vessel is known. The vessel is that of the route most living survivors left by, the first survivor's on a tie. The sail and the Gulf Stream land as a raft; the fishing boat and the wreck as a boat. Only the raft's lines speak of a raft.

#### Scenario: Solo, in on the dolphins
- **GIVEN** one offline player who left the last island with the dolphins and lands alive
- **WHEN** the ending plays
- **THEN** it is *Solo*, and its second page tells the dolphins letting them go, with no raft in it

#### Scenario: Most of the party decides
- **GIVEN** three survivors, two who came with the dolphins and one on the raft
- **WHEN** the ending plays
- **THEN** it tells the dolphins

### Requirement: A loss line only after a loss
A `loss` slot in an ending scene SHALL show the scene's loss lines only when someone was lost: a player dead or gone, or a companion met and not arrived. *Los que llegamos* sets its empty chair there; *Solo* counts heads there for the last of a party.

#### Scenario: Two who both made it
- **GIVEN** two players who land, no companion met and nobody dead
- **WHEN** the ending plays
- **THEN** it is *Los que llegamos*, with no empty chair

#### Scenario: The last of a party
- **GIVEN** a 4-player run whose last living player lands alone after 3 drowned
- **WHEN** the ending plays
- **THEN** it is *Solo*, and after the vessel's line they count heads and get one

### Requirement: El Niño
*El Niño* SHALL be a landing ending with its own handwritten scene in Yunior's voice, read back before the libreta like the other landings, under the landing heading. It SHALL be picked when a companion whose NPC names El Niño as its arrival ending arrives with the party, whoever else lived or died, unless the run ended `devuelto`. An NPC that names no arrival ending changes no pick. With exactly 1 player it plays the same as with four.

#### Scenario: A lone balsero brings the kid ashore
- **GIVEN** one offline player who lands with a companion whose NPC names El Niño as its arrival ending
- **WHEN** the summary shows
- **THEN** the card opens on "El Niño." before the libreta, and the summary counts one companion saved

#### Scenario: The kid did not make it
- **GIVEN** one offline player who lands after that companion died
- **WHEN** the ending is picked
- **THEN** it is *Solo*, not *El Niño*

#### Scenario: Caught with the kid
- **GIVEN** a party with that companion aboard, rammed on the final crossing
- **WHEN** the ending is picked
- **THEN** it is *Devuelto*

### Requirement: Keepsakes opened by a favour
An `UNLOCK_KEEPSAKE` effect SHALL set the run flag `keepsake_<keepsake id>`. When a run ends, every peer SHALL open in its own profile, for good, each keepsake that a run flag of that form names and that the profile does not hold yet, and name it on the summary like any keepsake opened at that run's end; an id that is no keepsake opens nothing. The keepsake's own unlock still opens it too. The *Nudo del pescador* SHALL open after three raft crossings or when the party hands Ramón his son's photo. Solo: the one player's profile opens it.

#### Scenario: Solo, the photo opens the knot
- **GIVEN** a 1-player offline run that handed Ramón the photo, on a profile without the knot
- **WHEN** the run ends
- **THEN** the profile holds `nudo_pescador` and the summary names "Nudo del pescador"

#### Scenario: Every player of the party
- **GIVEN** a host and a client whose party handed Ramón the photo (with 1 player it is that player's profile)
- **WHEN** the run ends
- **THEN** both profiles hold the knot

### Requirement: Ramón in the endings
Ramón's ending roles SHALL be data on his NPC: when he arrives with the party, a line on the beach of *Todos* and of *El Niño* (whose scene gains a `beach` slot after its first page) and at the pier of *Los que llegamos*; when he died, a line at the empty chair of *Los que llegamos*, and when he was left behind, another there; in *Devuelto*, while he is alive with the party (`companion_ramon_alive`), a line on the cutter's deck (a new `deck` slot after the deck page): "Al guardacostas Ramón no tiene que presentarse. «Otra vez tú, viejo». «Otra vez yo». Y le enseña la foto, por si acaso."; and in *Los que llegamos*, when the party rode his boat (`rode_with_ramon`) and he never came along (no `ramon_photo`), the mention at the pier. A slot nobody fills adds no page. Solo: a lone player who lands with him gets *Todos*.

#### Scenario: Solo, Todos with him
- **GIVEN** one offline player who lands with Ramón and lost nobody
- **WHEN** the ending is picked
- **THEN** it is *Todos* and its beach holds Ramón's line

#### Scenario: Rode his boat, never came
- **GIVEN** a run that rode La Esperanza and never handed over the photo, ending in *Los que llegamos*
- **WHEN** its pages are made
- **THEN** the pier holds the mention, and no other Ramón line shows

#### Scenario: Left on the last cay
- **GIVEN** a run whose party joined Ramón and landed without him, having lost him
- **WHEN** its pages are made
- **THEN** the ending is *Los que llegamos* and the empty chair holds his left-behind line

### Requirement: The ending's picture
A run whose ending has a picture SHALL show it behind that ending's scene: a drawn place seen from above in the game's own ground art, at the hour the ending names, with the props its data lists. *Todos* SHALL show the party walking up a beach at dawn from the vessel they landed in; *Los que llegamos* the survivors at the root of a pier in the morning beside a row of chairs; *Solo* the lone survivor at a pay phone at dusk with a trail of footprints from the waterline; *Devuelto* the party crouched on the cutter's deck at night, a coast guard standing over them and the coast's lights behind; *El Niño* the kid at the waterline at sunrise with the others behind him. A prop tied to a vessel SHALL show only when the party landed in that vessel, and a prop tied to a run flag only while that flag holds (the galleguito, `galleguito_a_bordo`). The scene's pages SHALL be written on a caption card low on the picture, like subtitles, its first page (the title) as the caption's heading and its last two lines on show, keeping to the lower half of the screen so the people stay in view; after a landing, once the scene's pages are written, the picture SHALL darken under the shade and the libreta SHALL be read back on the centred card as before. Reading times, presses and the end of the card SHALL be as before. The picture SHALL be drawing only, made on each peer from its own summary and never sent. An ending with no picture SHALL play the card as before. Solo: the picture works with one player and needs no teammate.

#### Scenario: Solo, a lone balsero lands
- **GIVEN** one offline player whose final crossing ends with them alive
- **WHEN** the summary shows
- **THEN** the *Solo* picture is behind the card with exactly one figure drawn in that player's look, at the pay phone, and the caption's heading is "Solo."

#### Scenario: The libreta after the picture
- **GIVEN** that landing card, with the scene's pages written
- **WHEN** the first libreta entry is written
- **THEN** the caption hides, the shade darkens over the picture and the centred card shows the libreta entry

#### Scenario: Devuelto
- **GIVEN** one offline player whose raft the cutter rams on the final crossing
- **WHEN** the summary shows
- **THEN** the *Devuelto* picture is behind the caption with that player crouched on the deck, and the card ends after the scene's pages

#### Scenario: The galleguito rode the last crossing
- **GIVEN** a landing in *Todos* with the flag `galleguito_a_bordo` set
- **WHEN** the picture is drawn
- **THEN** the gull stands on the sand ahead of the party; without the flag there is no gull

### Requirement: Who stands in the picture
The picture SHALL draw the living players, in the summary's order, each in their own look (their slot's clothing and their *pinta*), then the companions who arrived, in NPC id order, each in their NPC look; a companion with no look SHALL be left out rather than drawn as anyone else. The companion whose NPC names the ending as its arrival ending (Yunior in *El Niño*) SHALL stand at the picture's lead spot when it has one. In a picture with chairs (*Los que llegamos*), there SHALL be one empty chair for each loss: one for each lost companion (any fate but arrived or stayed), with what their empty-chair role leaves on it (Papo's dented flask, Dayana's aloe, Alfredo's pills, Marisol's coconut, Ramón's son's photo, El Chino's internet card, Tomás's cap, Yusnavy's baseball), then one plain chair for each dead player. Every peer SHALL draw the same people in the same places.

#### Scenario: Two players, Papo lost
- **GIVEN** two players who land after Papo died of thirst
- **WHEN** the *Los que llegamos* picture is drawn
- **THEN** two figures stand at the pier in their own looks and one empty chair carries the dented flask

#### Scenario: The kid leads
- **GIVEN** one offline player who lands with a companion whose NPC names *El Niño* as its arrival ending
- **WHEN** the picture is drawn
- **THEN** that companion stands at the lead spot at the waterline and the player stands behind

#### Scenario: Both peers draw the same party
- **GIVEN** a host and a client who land together
- **WHEN** each summary shows
- **THEN** both pictures draw the same two figures, in the same looks, at the same places

### Requirement: Caridad in the ending
Every ending scene SHALL give Caridad a line among its credits while the run flag `caridad_lamp` is set, whether or not anyone met her this run: in *Todos* she puts the lamp out at dawn because the whole raft passed; in *Los que llegamos* she leaves it burning in case someone is still out; in *Solo* she watches one light cross; in *Devuelto* she lights it again the next night; in *El Niño* she tells the lamp a child passed. Her credits line comes before El Chino's narration in *Todos* (NPCs fill a slot in id order). While `caridad_carta` is also set, the scenes of a landing SHALL add the letter's line after hers: read aloud at Octavio's grave when `caridad_verdad` is set, kept by a neighbour of the house where he lived otherwise; *Devuelto* says the letter came back dry in its plastic. Without `caridad_lamp` no line of hers shows. Solo: the same lines; *Solo* is the scene a lone survivor gets.

#### Scenario: Todos with the lamp lit
- **GIVEN** a run that ends in *Todos* with `caridad_lamp` set and El Chino arrived
- **WHEN** the scene's pages are built
- **THEN** Caridad's *Todos* line is a page of the credits, before El Chino's

#### Scenario: Never met, still there
- **GIVEN** one offline player whose run ends in *Solo* with `caridad_lamp` set and no companion
- **WHEN** the scene's pages are built
- **THEN** Caridad's *Solo* line is one of the pages

#### Scenario: The letter, told or not
- **GIVEN** a run that ends in *Los que llegamos* with `caridad_lamp` and `caridad_carta` set
- **WHEN** the scene's pages are built, once with `caridad_verdad` set and once without
- **THEN** the first has the grave's letter line after her line, and the second the neighbour's

#### Scenario: No lamp, no Caridad
- **GIVEN** a run that ends in *Devuelto* without `caridad_lamp`
- **WHEN** the scene's pages are built
- **THEN** no page is Caridad's

### Requirement: A skill taught by a lesson
A lesson (Caridad's, through the ADD_SKILL_LEVEL effect) SHALL raise a player's skill by a number of levels at once, on the host: the XP becomes the table's XP for the new level, never less than the player had and never past the cap. A lesson that makes the skill the player's own SHALL do so first, so the skill stops at 5 from then on, for the rest of the run, as a background's own; a background's own skill stays own. The player reads one level line on their notice row for the level reached ("Le vas cogiendo la vuelta: Navegación 3"), the run menu row shows the new level, and every peer holds it through the practice state it already receives (a joiner with no line). Practice afterwards adds XP as before. A lesson that changes nothing shows no line. Solo: the same for one offline player.

#### Scenario: Solo, the lesson's two levels
- **GIVEN** one offline player who is not a Maestro, with Navegación 1 (14 XP)
- **WHEN** a lesson raises Navegación two levels and makes it their own
- **THEN** they have 60 XP and Navegación 3, the notice row reads "Le vas cogiendo la vuelta: Navegación 3", and more crossings can take it to 5

#### Scenario: A Maestro's own skill
- **GIVEN** a Maestro with Navegación 4
- **WHEN** a lesson raises Navegación two levels
- **THEN** their Navegación is 5, the line reads "Ya eres un bárbaro: Navegación 5", and their XP is 150

#### Scenario: A client hears it
- **GIVEN** a host and a client, the client's player taught Navegación two levels from 0, made their own
- **WHEN** the client reads its copy of its own player
- **THEN** it holds Navegación 2 with a cap of 5, and its notice row shows the level line

### Requirement: Rodríguez's favour in the ending
When the run is marked by Rodríguez's favour (`captura_trato`), each of the five ending cards SHALL show one more line after its other epilogue lines and before its credits: in every landing ending, that night Rodríguez draws a little star in the margin of Caridad's old book; in *Devuelto*, no handwriting helps on the boat that takes the party back. Ending selection does not change, and a run without the favour shows neither line. Every peer shows the same card, and the same holds with 1 player.

#### Scenario: Solo landing after the favour
- **GIVEN** a 1-player run that used Rodríguez's favour and lands
- **WHEN** `solo` plays
- **THEN** its card shows the star line after the piling line and before the credits

#### Scenario: Returned after the favour
- **GIVEN** a 1-player run that used the favour and ends in `devuelto`
- **WHEN** the card shows
- **THEN** it shows the *Devuelto* line, not the star line, before the credits

#### Scenario: No favour, no line
- **GIVEN** a run that never used the favour
- **WHEN** any of the five cards shows
- **THEN** neither line is on it

### Requirement: Run log
Each install SHALL keep its last 8 runs, newest first, in its profile: run number, islands reached, days, whether the party landed, how the run ended, and the ending its player read, if any. A run with an ending SHALL be listed by the ending's name. The Recuerdos page SHALL show the last 4. A malformed entry in the file SHALL be dropped, not shown. Solo and co-op log the same way; nothing is synced between peers.

#### Scenario: Solo run logged
- GIVEN exactly one player offline
- WHEN a run that reached island 3 on day 2 ends with the player drowned
- THEN the Recuerdos page's Bitácora shows that run first, with island 3, day 2 and the cause

#### Scenario: Log bound
- GIVEN a profile with 8 logged runs
- WHEN another run ends
- THEN the profile still holds 8, and the oldest is gone

#### Scenario: A landing is listed by its ending
- **GIVEN** exactly one player offline whose fifth run landed alone on day 4
- **WHEN** the Recuerdos page shows
- **THEN** the Bitácora's first line reads "5 · Solo, día 4"

### Requirement: The between-runs layer is held to a measured band
The run bot's table SHALL measure difficulty with a careful player who knows only what it has seen (`--policies=attentive --sight=11`), over run seeds 1 to 20, solo and with four players. With nothing carried between runs that player SHALL win 35% to 55% of runs; at Experiencia level 0 with every keepsake opened (the Medalla and the Nudo chosen), every skill carried to its cap and every boost at its top rank (`--meta=0`) it SHALL win at most 65%. The novice SHALL win at most 15% with nothing carried. The permanent layer is held to that band by these numbers: carried skill XP never lifts a skill past level 2 (`experiencia_tuning.tres` `carry_cap_level`), the Nudo del pescador cuts rock and debris damage to the raft by 15%, and Pomo de agua, Soga and Cuero curtido have one rank each (Aguante two, Chispa one). Experiencia levels themselves are not held to a win rate: a level is gained per lost run and two are lost per landing, so a player settles where they land about one run in three. With exactly 1 player the same holds.

#### Scenario: A veteran's solo run
- **GIVEN** exactly one player offline at Experiencia level 0 whose profile owns every boost at its top rank
- **WHEN** the run starts
- **THEN** they carry 1 rope, 1 rain cup and 1 flint and steel, their thirst drains at ×0.95, and their downed timer is 20 s longer

#### Scenario: Carried skills stop at level 2
- **GIVEN** a profile that carries 500 Pesca XP
- **WHEN** a run starts
- **THEN** Pesca starts at 30 XP (level 2), and practice that run goes past it

#### Scenario: The knot
- **GIVEN** a raft whose living rider carries the Nudo del pescador
- **WHEN** a rock hits it
- **THEN** the raft takes 85% of the damage it would take without the knot

### Requirement: Doctor Alfredo in the ending
*Todos* and *Los que llegamos* SHALL hold a `pier` slot after the line that brings the party to the pier, which Doctor Alfredo arrived SHALL fill with his speech. Dead, he SHALL fill *Los que llegamos*' `empty_chair` with his open bag of expired pills; left behind, with the line about Hialeah. With nobody filling it, the slot SHALL add no page.

#### Scenario: He made it, someone did not
- **GIVEN** a party that lands with the doctor after losing Papo
- **WHEN** *Los que llegamos* plays
- **THEN** after the coffee on the pier the doctor speaks

#### Scenario: His heart gave out
- **GIVEN** a party that lands after the doctor died
- **WHEN** *Los que llegamos* plays
- **THEN** his bag of pills is on the empty chair

### Requirement: Marisol in the ending
*Todos* SHALL end with a `baby` slot after its credits, which Marisol arrived SHALL fill with the baby's name (Esteban, like his father) as the last line of the credits. Marisol lost SHALL fill *Los que llegamos*' `empty_chair` with her coconut. With nobody filling it, the slot SHALL add no page.

#### Scenario: She arrives
- **GIVEN** a lone balsera who lands with Marisol
- **WHEN** *Todos* plays
- **THEN** its last page names the baby

#### Scenario: Everyone ashore
- **GIVEN** a party that lands with El Chino, Tania and Marisol
- **WHEN** *Todos* plays
- **THEN** El Chino's and Tania's credits come first and the baby's name is last

### Requirement: Tania in the ending
Tania arrived SHALL fill *Todos*' `credits` slot after El Chino's lines, so both narrate and her sign-off is last. *Los que llegamos* and *Solo* SHALL end with a `last_wall` slot, which Tania lost SHALL fill with the last thing she wrote on the post's wall, the final screen. With no companion filling it, the slot SHALL add no page.

#### Scenario: Both narrators ashore
- **GIVEN** a party that lands with El Chino and Tania
- **WHEN** *Todos* plays
- **THEN** El Chino's credits come first and Tania's hashtags are last

#### Scenario: A lone balsero who lost her
- **GIVEN** one offline player who lands after Tania drowned
- **WHEN** the ending is picked
- **THEN** it is *Solo*, and its last page is her wall

### Requirement: A companion who stayed
A companion whose fate is STAYED SHALL count as neither saved nor lost on the run summary, so it never rules out *Todos*, and SHALL fill no LOST role.

#### Scenario: He stayed, the rest arrived
- **GIVEN** a party of two that lands with Papo after leaving Tomás on the last island of his own will
- **WHEN** the ending is picked
- **THEN** it is *Todos*

### Requirement: El Viejo Tomás in the ending
Every ending scene SHALL hold a `wave` slot right after its title, which Tomás stayed SHALL fill with his wave from the last cay. Arrived, he SHALL fill *Todos*' `beach` and *Los que llegamos*' `pier`; died or left behind, *Los que llegamos*' `empty_chair` with his cap. With nobody filling it, a slot SHALL add no page.

#### Scenario: He waves in Solo
- **GIVEN** one offline player who lands after letting Tomás stay
- **WHEN** *Solo* plays
- **THEN** his wave is the page after the title

### Requirement: Yusnavy in the ending
*Todos* SHALL have an `inning` slot after the party's last words and before the credits. Yusnavy arrived SHALL fill it: he throws a stone out to sea and calls the end of the ninth. Yusnavy lost SHALL fill the empty chair of *Los que llegamos* with his patched ball. With no companion filling it, the slot SHALL add no page.

#### Scenario: A lone balsero brings Yusnavy ashore
- **GIVEN** one offline player who lands with Yusnavy
- **WHEN** the ending is picked
- **THEN** it is *Todos*, and it has his "Fin del noveno"

#### Scenario: With El Chino
- **GIVEN** a party that lands with Yusnavy and El Chino
- **WHEN** *Todos* plays
- **THEN** Yusnavy's inning comes before El Chino's credits, and El Chino has the last word

### Requirement: The other balseros in the credits
A run that did the other balseros' favour and never robbed them SHALL carry their line in the credits of every ending but Devuelto, staying with the storm key's family included; a run that robbed them SHALL carry another line in every ending's credits. The balseros with the washing-machine motor SHALL follow the same rule with their own two lines. One player's run reads them exactly as a party's does.

#### Scenario: Solo helped them
- **GIVEN** one offline player whose run did the favour and arrived, or stayed on the storm key
- **WHEN** the credits are read
- **THEN** the balseros' line of thanks is among them

#### Scenario: Robbed after being helped
- **GIVEN** a run that did the favour and later robbed them
- **WHEN** the credits are read
- **THEN** only the line of the robbery is read

### Requirement: The couple in the credits
With the run flag `boda_en_el_cayo`, the credits of every ending, Devuelto and staying included, SHALL have the couple's line, from the other balseros' own dialogue by an ending role.

#### Scenario: A solo ending after the wedding
- **GIVEN** a run of one offline player who attended the wedding
- **WHEN** its ending plays
- **THEN** its credits tell of the couple; without the flag they do not

### Requirement: The dark lighthouse in the ending
While `faro_prendido` is set, an ending's credits SHALL say that the lamp burned with nobody to tend it: one line for the four landings, one for *Devuelto*. While `caridad_carta_hallada` is set they SHALL say where the letter went, with or without the lamp: laid on Octavio's grave in a landing, back in Cuba in *Devuelto*. None of the lines of "Caridad in the ending" shows for these two flags. Solo: the same lines.

#### Scenario: Solo lands with both
- **GIVEN** one offline player whose run ends in *Solo* with `faro_prendido` and `caridad_carta_hallada` set
- **WHEN** the scene's pages are built
- **THEN** the unkept lamp's line and the found letter's line are pages of it, and no line has Caridad doing anything

#### Scenario: Returned
- **GIVEN** a run that ends in *Devuelto* with both flags set
- **WHEN** the scene's pages are built
- **THEN** *Devuelto*'s own two lines show, and the landings' do not

### Requirement: Los que se quedan
A run whose party stays with the family (island-generation "The chair on the family's porch") SHALL end there, though its island names a next one, with an ending of its own: "Los que se quedan." It is no landing and no loss. The run SHALL be counted, bank its islands' points and open what any run opens, but it SHALL move no Experiencia level, count no landing and carry skills at a lost run's share. The summary's heading SHALL read "Se quedaron" for a living player, and the runs log SHALL name the run by that ending ("se quedaron en el cayo" for one logged before endings were kept). Every living companion of the run SHALL count as arrived, each with one line at the family's table; someone lost, player or companion, SHALL leave one plate that stays full. The scene SHALL play on the card, over a picture of the house at dusk with Rosita on her porch, the living in their own looks, one empty chair for each loss and Florida's lights across the water. The other endings' epilogue lines (the gull, the piling, the car) SHALL not show: they belong to a last crossing nobody made. Solo: one player's stay is the whole ending.

#### Scenario: Solo, the lone player stays
- **GIVEN** one offline player at Experiencia level 3 on the storm key, after the hurricane and a day in the bed
- **WHEN** they hold interact on the chair to the end
- **THEN** the summary reads "Se quedaron", the card opens on "Los que se quedan.", the profile stays at level 3 with one more run and no more landings

#### Scenario: A companion at the table
- **GIVEN** a run that stays with Dayana alive and Papo dead
- **WHEN** the scene plays
- **THEN** Dayana's line at the table shows, and so does the plate that stays full, and Papo has no line

### Requirement: The hosts in an ending's picture
An ending's picture MAY name hosts, NPCs whose place it is, and SHALL draw each in their NPC look on a spot of their own, whoever the party is. They are not survivors and count for nothing. *Los que se quedan* names Rosita.

#### Scenario: Solo, Rosita on her porch
- **GIVEN** a run of one player that ended with them staying
- **WHEN** the picture is drawn
- **THEN** it shows one player and Rosita, and no empty chair

### Requirement: Every peer reads the same ending
At the run's end every peer, a player who joined late or came back included, SHALL hold the same ending, the same scene pages, the same list of who arrived and who died of what, and the same companions' fates as the host. A companion who asked to stay SHALL be known to every peer from the moment it asks. The landing card and the libreta stay each player's own. With exactly 1 player nothing is sent.

#### Scenario: Tomás stays while the last one ashore dies
- **GIVEN** a host, a client and a late joiner on the last island, where Tomás has asked to stay
- **WHEN** the first two leave on the raft and the third dies ashore
- **THEN** all three read that Tomás stayed, no companion lost, and the same pages with his wave

#### Scenario: Solo
- **GIVEN** a 1-player run, offline, on the last island with Tomás
- **WHEN** the player leaves on the raft and lands
- **THEN** the ending is *Solo*, Tomás stayed and nobody was lost

### Requirement: The door in Hialeah
Every ending in which somebody lands SHALL carry one line in its credits for a run that took the drowned man's letters: they were delivered at a door in Hialeah, and the party could say where he lies (when it covered him) or could not (when it only took the packet). A run that never found him, and *Devuelto*, SHALL have none. The same with one survivor.

#### Scenario: A lone survivor who covered him
- **GIVEN** a run of one offline player that covered the drowned man and landed
- **WHEN** the ending is read
- **THEN** its credits say she was told where he is, with his cross and his cap

#### Scenario: Sent back
- **GIVEN** the same run, captured on the last crossing
- **WHEN** *Devuelto* is read
- **THEN** it has no line about Hialeah

### Requirement: Hairs and hats won
When a run ends, each peer's profile SHALL keep every head it wins then and does not hold: one won by an item when anyone of the party put that item on during the run, one won by a count when the profile's lifetime count reaches it. The summary names each new one. A head is drawing only. Solo: the lone player's own deeds win them all.

#### Scenario: Solo, the yarey hat
- **GIVEN** one offline player who puts on a yarey hat
- **WHEN** the run ends, landed or not
- **THEN** the summary names it and *Tu pinta* offers it from then on

#### Scenario: Carried in the bag
- **WHEN** nobody puts the hat on
- **THEN** nothing is won

#### Scenario: One hat, four players
- **WHEN** one of four players wears the secret cay's hat
- **THEN** all four profiles keep it at the run's end

### Requirement: Endings seen
Each install SHALL keep the endings whose scene its player has read, in `user://perfil.cfg`. A player who died before the party landed reads none. The Recuerdos page SHALL list every ending: a read one by its name, any other as "¿?", each with one line on how it is reached. The run summary SHALL name the ending read, whether it is new, and how many of them are read. An ending's name and hint are read from its dialogue file. Nothing is synced between peers.

#### Scenario: A first landing alone
- **GIVEN** a new profile and exactly one player offline
- **WHEN** the player lands with nobody
- **THEN** the summary reads "Final nuevo: Solo. Llevas 1 de 6."

#### Scenario: An ending not read
- **GIVEN** a profile that has read only *Solo*
- **WHEN** the player turns the Recuerdos page to "Finales"
- **THEN** the other five read "¿?", and each says how it is reached when focused

#### Scenario: Dead before the landing
- **GIVEN** a party of 2 in which the client died and the host lands
- **WHEN** the summaries show
- **THEN** the host's profile keeps the ending and the client's does not

### Requirement: The closest thing to win
The run summary SHALL end what was won with one thing to try next: the closed keepsake whose count is furthest along, with that count; with none begun, a closed keepsake or an unread ending, a different one each run; with nothing left, no line. The Recuerdos page SHALL show the count of a closed keepsake that is begun. Looks left to win are never named.

#### Scenario: Two crossings of three
- **GIVEN** exactly one player offline who has crossed twice by raft, with Nudo del pescador closed
- **WHEN** the run ends
- **THEN** the summary's last line under "La experiencia" names Nudo del pescador and "(2 de 3)"

#### Scenario: Nothing left
- **GIVEN** a profile with every keepsake open and every ending read
- **WHEN** a run ends
- **THEN** the summary has no such line

### Requirement: Everyone who came is in the ending
Every companion who travelled with the party SHALL have at least one page of their own, about them, in the ending the run gets, whatever became of them. Arrived: in each landing they can arrive in (*Todos*, *Los que llegamos*, *El Niño*, *Los que se quedan*). Died or left behind: in *Los que llegamos*, and in *Solo*, whose `alone` slot after the call home holds what reminds the lone survivor of them (Tania and Yunior keep their `last_wall` page instead). Alive with the party when the cutter wins (`companion_<id>_alive`): on the deck in *Devuelto*. Yunior arrived has *El Niño*, whose scene is his. A companion never met SHALL not be named, and a slot nobody fills adds no page. With exactly 1 player, offline, the pages are the same.

#### Scenario: One of two companions makes it
- **GIVEN** one offline player who lands with Dayana after leaving Papo behind
- **WHEN** *Los que llegamos* plays
- **THEN** Dayana's calls have a page, and Papo has his empty chair

#### Scenario: Alone, remembering him
- **GIVEN** one offline player who lands after Papo died
- **WHEN** *Solo* plays
- **THEN** after "—Mami, llegué." a car that won't start brings Papo to mind

#### Scenario: On the cutter's deck
- **GIVEN** a party whose three companions are alive when the cutter wins
- **WHEN** *Devuelto* plays
- **THEN** each of the three has a page on the deck

#### Scenario: A companion added later
- **WHEN** a new companion ships with no page for one of these fates
- **THEN** the content test fails and names the companion and the ending

### Requirement: What to do next time
A death's row on the run summary SHALL say what the death could have been met with, after "Pa' que no te pase otra vez: ". The tip is the cause's own in `game/resources/dialogue/death_tips.tres` (kind DEATH_TIPS, one state per cause, picked by the run seed), else the creature's counter text (`hint_es`, `hint_en`). Every fixed cause except `removed` and `other`, and every creature that takes health, SHALL have one in Spanish and in English, of at most 160 characters. Players who died of the same cause hear it once, on the first of their rows. It is text only: it changes no run. The same with exactly 1 player offline.

#### Scenario: Solo, killed by the red crabs
- **GIVEN** a 1-player run whose player was killed by `raid_crab`
- **WHEN** the summary shows
- **THEN** the row says to stand ankle-deep in the water, get on the raft or light a fire

#### Scenario: A creature with no tip of its own
- **GIVEN** a player killed by `raya`
- **WHEN** the summary shows
- **THEN** the tip is the ray's own counter text

#### Scenario: Two players, one cause
- **GIVEN** a run in which two players died of thirst
- **WHEN** the summary shows
- **THEN** the first row has the tip and the second has none

### Requirement: The endings' pictures kept
On the "Finales" side of the Recuerdos page the focused ending SHALL show its picture over the line on how it is reached: a read one its own place ("The ending's picture"), with the player in the look they picked and the company the ending's data names for the album; one not read yet, or with no picture, an empty page that tells nothing of it. The level and the record SHALL show only on the keepsakes' side, and the log SHALL stand under the endings' names. The pictures are drawing only, read nothing but the endings kept and the look, and are the same with exactly 1 player, offline.

#### Scenario: Solo, an ending read
- **GIVEN** one offline player whose profile has read *Solo*
- **WHEN** they focus *Solo* on "Finales"
- **THEN** its pay phone at dusk shows with one figure at it, in that player's look

#### Scenario: Solo, an ending not read
- **GIVEN** the same profile
- **WHEN** they focus an ending that reads "¿?"
- **THEN** an empty page shows in the picture's place, over how that ending is reached

### Requirement: The run log speaks the language of now
Each entry of the run log SHALL keep the id of what ended this install's player, when something did, beside the word for it. The Recuerdos page SHALL name it in the language the game is in when the page shows, whatever language the run was played in. An entry with no id, or with an id the game does not know, SHALL show the word it was written with. Solo and co-op alike; nothing is synced between peers.

#### Scenario: Solo, played in Spanish and read in English
- **GIVEN** exactly one player offline whose run, played in Spanish, a reef shark ended
- **WHEN** the game is put in English and the Recuerdos page shows
- **THEN** the run's line ends in "Reef shark", and in "Tiburón de arrecife" once the game is back in Spanish

#### Scenario: A cause that is no creature
- **GIVEN** a run played in English that thirst ended
- **WHEN** the Recuerdos page shows in Spanish
- **THEN** the run's line ends in "sed"

#### Scenario: A run logged before
- **GIVEN** an entry with the word "Reef shark" and no id
- **WHEN** the Recuerdos page shows in Spanish
- **THEN** its line ends in "Reef shark"

### Requirement: An ending read before is told in other words
Each ending's scene SHALL have at least three tellings, in Spanish and in English. The first is the one other requirements quote. A telling SHALL have a page for every page of the first: the vessel the party landed in, the loss, what is always told and the epilogue lines. A page shows when the first telling's page would, under the same conditions and in the same place. The ending's name does not change.

What each NPC's ending role adds to a scene SHALL be written in at least two ways, in Spanish and in English, each with as many pages. A scene SHALL take an NPC's ways in turn with its tellings: the first way in the first telling, the second in the second, and round again. Tellings read one after another SHALL never give the same NPC the same words on two landings running, also when the first telling comes round.

The profile SHALL count how many times its player has read each telling of each ending. The next telling of an ending SHALL be the first its player never read and, with all read, the one read the fewest times, the first before the others. An ending that a profile had read before tellings were counted SHALL count as its first telling read once. In co-op every peer, a late joiner included, SHALL read the telling the host's profile has next as the run starts ("Every peer reads the same ending"), and each peer's profile SHALL count the one it read. The ending a run gets does not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the second landing
- **GIVEN** exactly one player, offline, whose profile has read "Solo" once
- **WHEN** they land alone again on the raft
- **THEN** the scene has the same name and as many pages, and every page after the name is in other words

#### Scenario: Solo, another ending
- **GIVEN** exactly one player, offline, whose profile has read "Solo" three times and never "Todos"
- **WHEN** they land with every companion they met
- **THEN** they read the first telling of "Todos"

#### Scenario: Solo, landing again with the same companion
- **GIVEN** exactly one player, offline, whose profile has read "Todos" once
- **WHEN** they land with Papo again and nobody was lost
- **THEN** Papo's page is his second way to step ashore, in the same place among the pages

#### Scenario: Two players
- **GIVEN** a host whose profile has read this ending once and a friend on their first run
- **WHEN** they land together
- **THEN** both read its second telling, and the friend's profile counts that one as read and not the first
