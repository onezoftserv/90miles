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
When a run ends on land, by `devuelto` or by the party staying with the family on the storm key, the game SHALL select an ending from flags in priority order: `devuelto` (whole party captured on the final crossing) → `se_quedaron` (the whole living party chose to stay, "Los que se quedan") → `el_nino` (a companion whose NPC names El Niño as its arrival ending, Yunior, arrived) → `solo` (exactly one survivor, any party size) → `todos` (at least one companion came along; none of those who came was lost; no player dead or gone) → `los_que_llegamos` (any other outcome). Survivors are the players and companions who reach land. A player who died or left the party is a loss. Each ending has a handwritten scene with slots filled by who is present, by the vessel the party landed in, and by whether anyone was lost.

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
Keepsakes SHALL be KeepsakeData item files. They SHALL open on this install's lifetime record in `user://perfil.cfg` at a run's end (first run finished, a shark killed, three raft crossings finished alive, getting up after going down, a coast guard capture, a landing, the storm key reached, Yusnavy ashore on a landing, a landing as a Músico), be chosen on the Recuerdos page (at most 2, opened ones only), and ride in the bag from the run's start. A keepsake that opens while fewer than 2 are chosen SHALL be chosen at once; it never takes the place of a chosen one. The run's kills SHALL count before the keepsakes open. In co-op each player brings their own: the client sends its choice and the host keeps keepsake files only, at most 2, no repeats, once a run. Every unlock SHALL be earnable by exactly one player offline.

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

#### Scenario: Solo, a shark killed tonight
- **GIVEN** exactly one player offline without *Cuchillo del abuelo*, whose run killed a reef shark
- **WHEN** the run ends
- **THEN** *Cuchillo del abuelo* is opened that night, the summary names it, and the closest thing to win is something else

#### Scenario: Solo, one place free
- **GIVEN** exactly one player offline with one keepsake chosen, whose run opens two
- **WHEN** the run ends
- **THEN** the first of the two is chosen too and reads "Ya va en tu bulto.", the other reads "Escógelo en Recuerdos.", and the one chosen before stays

### Requirement: Difficulty baseline
Run 1 SHALL use full difficulty: no drain reductions, full patrol rate, no tutorial beyond the intro.

#### Scenario: First run
- GIVEN a new profile
- WHEN run 1 starts
- THEN meters drain at full rate, patrols run at full rate, and no tutorial plays after the intro

### Requirement: Experiencia levels (world easing)
Each lost run (every player dead, or returned) SHALL add one Experiencia level (max 8), persisted in the install's profile (`user://perfil.cfg`, section `experiencia`). Per level the world SHALL apply: thirst and hunger drain ×0.96 (compounding, min ×0.72; a-solas, it was ×0.97 and ×0.76), patrol period +10 s, downed timer and solo last stand +5 s, and on every island of the journey a quarter more of the island's own driftwood and coconuts. The share is of what the island lays of each for this party at its stage: its pick-ups by their own count, its palms by theirs, rounded to the nearest unit. An island that lays none of an item gets none of it, so the late islands stay thinner than the early ones at every level (sin-regalo; it was one driftwood and one coconut per island, flat). Per level the party's shared raft SHALL also lose 5% less of its integrity to every hit (a rock, a waterspout, a squall, a shark, debris; not a leak, and not a board) and 10% less of its lashing wear to every landing, and the run's last island, where it is a bar or a buoy with no palms, SHALL hold a quarter of a rope for each player beside its driftwood, rounded: none at level 1, one at levels 2 to 5, two from level 6 (la-mano-del-mar). At level 0 none of this applies. A landing SHALL subtract 2 levels (min 0). Abandoning a run from the menu moves no level (what it pays: "A run that goes on without its player"). In co-op the host's level applies to the world and to every player's downed timer, because a client's profile is its own file and the host never trusts a client-reported value; the host sends the level to joiners in the world state. The secret cay is not an island for the per-island driftwood and coconuts: its contents never grow with levels, solo or co-op. Every page SHALL call the level by what it is, the sea's help ("Ayuda del mar"), and never "Experiencia" or a level of the player's. The summary SHALL show the new level and the old one, but for a level that was 0 and is 0, as when a player at level 0 lands, which it leaves out (ui-shell, "News on the summary's buttons"). A level gained, or kept above 0, adds the level's line and what it eases next run (thirst and hunger, coconuts and driftwood, the hits to the raft, in the tuning's numbers); a client reads instead that on someone else's boat the owner's help applies. A level lost to a landing says that the party landed: to a player who made it, in a sentence that changes with their landings ("What a landing says of the sea's help"); to one who had died before, that their people arrived and that the sea took it as a challenge. At level 0 a player who has landed SHALL not be called a stranger on the Recuerdos page, nor be told that the sea has not eased anything yet. The Recuerdos page SHALL show, under the level and its line, what the level eases in the tuning's numbers (the drains, the islands' share, the patrol's and the downed seconds, what the raft's hits and landings lose) and how a run moves it (a loss adds one level, a landing takes two). Every number is data (`experiencia_tuning.tres`). (Changes docs/GAME_DESIGN.md §14 "Difficulty and carry-over".)

#### Scenario: Fourth run
- GIVEN three lost runs and no landing
- WHEN a new run starts
- THEN thirst and hunger drain at ×0.885, patrols loop 30 s longer, the downed timer is 15 s longer, and each island of the journey holds 3/4 more of its own driftwood and coconuts, rounded: a lone player's sandbar holds 14 driftwood (8 at level 0) and 12 coconuts (7)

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
- THEN under "Ayuda del mar: 3 de 8." and its line it reads "Sed y hambre −12%, coco y madera +75% por isla", the patrol's 30 s and the downed 15 s, "La balsa pierde 15% menos con cada golpe y 30% menos al llegar.", and "Si pierdes, la ayuda sube un nivel; si llegas, baja dos niveles; si lo dejas a medias, igual.", and last "En partida ajena cuenta la ayuda de quien hospeda." (`cada-oficio-cumple`)

#### Scenario: Solo, the raft at the top level
- GIVEN exactly one player offline at Experiencia level 8 on a raft at 100
- WHEN a rock that takes 40 at level 0 hits it, and it then lands from an island of ramp stage 3
- THEN the rock takes 24 and the landing 9 (45 at level 0)

#### Scenario: Solo, rope on the last bar
- GIVEN exactly one player offline who lands on the final bar
- WHEN the player is at Experiencia level 8, and when at level 0
- THEN two ropes lie beside its driftwood at level 8, enough for two mends, and none at level 0

#### Scenario: A landing tightens the world
- GIVEN a profile at level 5
- WHEN the party lands
- THEN the profile is at level 3 and the summary says "Ayuda del mar: 3 (antes 5)"

#### Scenario: No bonus on the cay
- GIVEN a 1-player run at Experiencia level 8
- WHEN the party lands on the secret cay
- THEN it holds its listed coconuts and driftwood, with no extra driftwood or coconut

#### Scenario: Solo
- GIVEN exactly one player offline whose profile is at level 3
- WHEN the run starts
- THEN the run plays at level 3, and a lost run leaves the profile at level 4

#### Scenario: Solo, what a loss gives
- **GIVEN** exactly one player offline at level 2
- **WHEN** the run is lost
- **THEN** the summary reads "Ayuda del mar: 3 (antes 2). Ya sabes dónde 'tá el agua. La próxima viene más suave: sed y hambre −12%, coco y madera +75% por isla, golpes a la balsa −15%."

#### Scenario: Solo, a champion
- **GIVEN** exactly one player offline at level 0 whose run lands
- **WHEN** they open the Recuerdos page
- **THEN** it reads "Ayuda del mar: 0 de 8. El mar ya sabe quién tú eres: por eso no te regala na'." and, under it, only how a run moves it and whose help counts in somebody else's run

#### Scenario: A friend dead before the landing
- **GIVEN** a party of two at level 5 whose first player died on island 5 and whose second lands
- **WHEN** the first player's summary and log are read
- **THEN** the summary reads "Ayuda del mar: 3 (antes 5). Tu gente llegó, y el mar se picó: eso es respeto." and the log "Tu gente llegó", with the day

### Requirement: Experiencia carry-over
At a run's end each peer SHALL keep in its profile (`user://perfil.cfg`): per skill that grows with use, 50% of the XP its player earned that run (rounded down) after a loss and 100% after a landing, added to what was carried, never past level 2 (`carry_cap_level`, "The between-runs layer is held to a measured band"); and every recipe a run taught (not a loan) that names no background. A background's own recipe a run taught (Ramón's salting, the page's caulking) SHALL last that run only, and the host SHALL pass over one that a profile still lists. The next run's player SHALL start with the carried XP (clamped by the host to that level and the skill's cap) and know the kept recipes. The plants the party identified are kept too ("Identified plants are kept"). Escape routes, NPC trust and map knowledge are not carried yet. No map knowledge, route or hiding spot from the secret cay or its pieces (secret-cay) is ever carried, solo or co-op. (Changes docs/GAME_DESIGN.md §14 "Difficulty and carry-over".)

#### Scenario: A lost run keeps half
- GIVEN exactly one player offline, a Pescador, who earned 30 Construcción XP and 6 Pesca XP past his start
- WHEN the run is lost
- THEN the profile carries 15 Construcción XP and 3 Pesca XP, and the next run starts with Construcción 15 and Pesca 10 (his own start)

#### Scenario: Carried XP stops at level 2
- GIVEN a profile carrying 500 Pesca XP
- WHEN the next run starts
- THEN Pesca starts at 30 XP (level 2), and practice that run goes past it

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
Each island a run reached (the sandbar counts) SHALL bank 1 Experiencia point in the install's profile (max 12 banked). On the Recuerdos page the player SHALL buy ranks of boosts from `puntos_tuning.tres` (downed seconds, a thirst factor, an item to start with), which stay until given back for their points. The host SHALL apply each player's ranks once a run, keeping known boosts at most their top rank. In co-op each player spends their own. Every page SHALL call them points ("Puntos"). The run summary SHALL name the points a run banked and how many there are, say when the bank holds no more (as the Recuerdos page does), and what they are for: while they pay for nothing yet, what the cheapest thing left costs, a boost or something for the raft; with every boost bought and nothing for the raft yet, a name for it that the bank pays for now, another each run, or that it is worth saving for one when it pays for none. It SHALL say nothing of points once they buy nothing at all. The secret cay is not an island reached and grants no point, solo or co-op. (Changes docs/GAME_DESIGN.md §14 "Difficulty and carry-over".)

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

#### Scenario: Solo, one point
- **GIVEN** exactly one player offline whose first run ends on the first island, with no boost bought
- **WHEN** the summary shows
- **THEN** it reads "Puntos: +1 (tienes 1). Ve juntando: en Recuerdos lo más barato vale 2.", and "Gástalos en Recuerdos." once they have 2

#### Scenario: Solo, two points and every boost
- **GIVEN** exactly one player, offline, with every boost, one name for the raft and an empty bank
- **WHEN** a run that banked 2 points ends
- **THEN** it reads "Puntos: +2 (tienes 2). Ve juntando: en Recuerdos lo más barato vale 3.", and the Recuerdos page "Puntos: 2. Ve juntando pa' la balsa."

#### Scenario: Solo, every boost bought
- **GIVEN** exactly one player offline who owns every rank of every boost and nothing for the raft
- **WHEN** a run ends
- **THEN** the summary says what the run banked and how many points they have, and that these are enough for a name of the raft's list, by that name

#### Scenario: Nothing left to buy
- **GIVEN** exactly one player offline who owns every rank of every boost, every name and everything that flies
- **WHEN** a run ends
- **THEN** the summary has no line about points

#### Scenario: Solo, a full bank
- **GIVEN** exactly one player offline with every boost bought, nothing for the raft and 9 points
- **WHEN** a run that reached 6 islands ends
- **THEN** the summary reads "Puntos: +3 (tienes 12 y no caben más). Te alcanza pa' ponerle a la balsa" and one of its names, and the Recuerdos page "Puntos: 12. No caben más: gástalos en la balsa."

### Requirement: NPC memory
Everybody a player can talk to on the way SHALL remember them (`remembers_across_runs`), except the drowned man, the smugglers and Teniente Delgado: they SHALL greet a player who met them in an earlier run with other lines than a stranger's, everyone but Rodríguez in at least two ways that take turns as "Nobody starts over" says. Ramón, Caridad, Fefa, Mirta, Tito, El Loco and Rodríguez SHALL have a further set from the fourth such run on. The profile SHALL count the runs in which its player met each of them, once a run, however the run ended: finished, given up, or kept and then replaced by a new one; for Rodríguez, being questioned by him is meeting him. The nine companions with a greeting for it (condition `LANDED_WITH`) SHALL greet a player whose earlier run landed in Florida with them aboard by speaking of that landing; once heard, in that run or any before, that greeting SHALL give way to the others. The counts SHALL reach the host with the player's keepsakes, checked there, and each player SHALL be greeted by their own past; Rodríguez opens so when anyone he holds is known to him. A greeting that answers this run or its place (a trip shared, the photo in hand, the hurricane, the stolen dinghy, a second capture, the mangrove, the dark lighthouse, the freighter) SHALL come first. A known face's greeting SHALL still say what a player needs to know there, in every one of its ways, and none SHALL say where they met before, what was traded or how an earlier run ended, but for the greeting of a landing together. It changes words only: no price, favour or trust. In v3 the AI context of an important NPC SHALL include `returning: true` for such a player.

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

#### Scenario: Solo, they made it together
- **GIVEN** a 1-player offline profile with one run that landed in Florida with Papo aboard
- **WHEN** the next run's player first talks to him, and the first time of the run after that
- **THEN** the first time he speaks of the day they made it, and the second he greets them as a face he knows

#### Scenario: Solo, a run given up
- **GIVEN** a 1-player offline profile whose first run met Ramón and was given up
- **WHEN** the next run's player first talks to him
- **THEN** he greets them as a face he knows, and the profile counted one run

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
The run summary SHALL show one row per player: the name and fate, then a Cuban one-liner (for a player who died, the one for their cause, survival-meters "Cause ids" or `removed`; for a survivor, the one for the route they left by, "Survivor one-liners"), then, for a death, one tip line on what to do next time ("What to do next time"), hidden when there is none. Each row's entry SHALL carry the cause as the field `cause`, empty for a survivor, whose row shows the route they left by. Solo shows the one row; co-op shows the reader's own player first, then the others under what the run won: living players in peer order, then removed players in removal order. A player removed after a disconnect went home, and SHALL NOT be said to have died: their fate reads "Se desconectó".

#### Scenario: A solo death by thirst
- **GIVEN** a 1-player run with run seed 0
- **WHEN** the player dies of thirst and the summary shows
- **THEN** the one row reads "Balsero: Murió (sed)", its entry's `cause` is `thirst`, its one-liner is line `death_thirst_1` and its tip line reads "Pa' que no te pase otra vez: " and the first tip of `thirst`

#### Scenario: Every player's fate in co-op
- **GIVEN** a run with run seed 0 in which Balsero died of thirst, a reef shark killed Dayana while she was downed, and Papo was removed after a disconnect
- **WHEN** Balsero's summary shows
- **THEN** the rows read "Balsero: Murió (sed)", "Dayana: Murió (Tiburón de arrecife)" and "Papo: Se desconectó", in that order, with the one-liners `death_thirst_1`, `death_reef_shark_1` and `death_removed_1`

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
A cause SHALL pick its one-liner from the run seed: the n-th player (counting from 0) in the summary with that cause starts at line number (run seed + n) modulo the cause's line count, and gets the first line from there on that the host's player had not read when the run began, or was last gone on with, and that this summary has not said yet; once all were read, the one read longest ago. The host rolls a new run seed at every run start and sends it with the world state, and with it the one-liners its player has read, so every peer, a late joiner included, shows the same line. Every player SHALL keep all the one-liners their summary showed as read, their friends' included; a summary nobody saw and the way off of a run sent back leave none read. With exactly 1 player, offline, that player's reading decides and nothing is sent.

#### Scenario: Pinned by the seed
- **GIVEN** run seed 5, ten thirst lines and a host who has read none of them
- **WHEN** one player dies of thirst
- **THEN** the one-liner is `death_thirst_6`

#### Scenario: Two players with one cause
- **GIVEN** run seed 0 and a host who has read none of them
- **WHEN** two players die of thirst
- **THEN** the first in the summary gets `death_thirst_1` and the second `death_thirst_2`

#### Scenario: The same line on every peer
- **GIVEN** a host and a client in a run with run seed 7
- **WHEN** the client joins
- **THEN** the client's world state has run seed 7 and the one-liners the host has read, so both summaries pick the same lines

#### Scenario: Solo, the same seed twice
- **GIVEN** a 1-player offline profile that read `death_thirst_1` in the run before
- **WHEN** another run whose seed picks that line ends by thirst
- **THEN** the one-liner is `death_thirst_2`

#### Scenario: An evening with the same friends
- **GIVEN** a host and a client who play four runs in a row, all of the same seed, in which both drown
- **WHEN** each summary shows
- **THEN** both screens say the same two lines, none of them said by an earlier one

#### Scenario: Read with friends, then alone
- **GIVEN** a client whose summary said `death_thirst_1` over a friend's row
- **WHEN** they play a run alone whose seed picks that line, and it ends by thirst
- **THEN** the one-liner is `death_thirst_2`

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
- **THEN** it reads "Compañeros: 1 a salvo, 0 sin llegar" and shows no "Textos" line

### Requirement: Restart from the summary
A 1-player run summary SHALL offer "Otra vez", which starts a fresh solo run at once (offline, with no title or lobby in between), beside "Volver al inicio". A co-op host's summary offers "Otra vez" too ("Rematch from a co-op summary"); a client's has none, and neither has the summary of a co-op host who gave the run up, since the party is gone, and a client's summary stays on screen when the host leaves.

#### Scenario: The solo buttons
- **GIVEN** a 1-player run that has ended
- **WHEN** the summary shows
- **THEN** "Otra vez" has the focus and "Volver al inicio" sits beside it

#### Scenario: The host leaves after the run
- **GIVEN** a client on its run summary
- **WHEN** the host goes back to the title
- **THEN** the client's summary stays, says the host closed the game, offers no "Otra vez", and "Volver al inicio" returns to the title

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
The summary of a co-op host whose run ended SHALL offer "Otra vez", with the focus, beside "Volver al inicio". It takes every player still connected to the lobby of a new run, with no one joining again (coop-networking "Rematch with the same party"). A client's summary shows the note "Esperando a quien hospeda…" instead, with "Recuerdos" in focus. When the host picks "Otra vez", a client's summary SHALL stay up, with whatever it has open (the ending's scene, Recuerdos): the note turns to "Ya se está armando otro viaje. Mira lo tuyo, pero no te duermas: sale cuando diga quien hospeda." ("Another run is getting ready. See how you did, but don't doze off: it leaves when the host says.") and "Al bote" ("To the boat") shows, in focus unless a page is open; it takes that player to the lobby they are already in. Until then the host's lobby SHALL read "(mirando lo que ganó)" ("(seeing what they earned)") beside their name. If the host starts the run first, they go into it with everyone. What they choose or buy on that summary SHALL count for the new run. A host alone gets the same "Otra vez" and a lobby with only themselves; a solo run keeps its own "Otra vez" ("Restart from the summary").

#### Scenario: The co-op buttons
- **GIVEN** a host and a client whose run has ended
- **WHEN** their summaries show
- **THEN** the host's offers "Otra vez", with the focus, beside "Volver al inicio", and the client's offers "Recuerdos", with the focus, and "Volver al inicio", with the note "Esperando a quien hospeda…"

#### Scenario: A host alone again
- **GIVEN** exactly 1 player hosting, with nobody joined, whose run has ended
- **WHEN** they pick "Otra vez"
- **THEN** the lobby shows with them alone and "Empezar viaje", on the port they already opened

#### Scenario: A friend still reading
- **GIVEN** a host and a client on their summaries, the client with its Recuerdos page open
- **WHEN** the host picks "Otra vez"
- **THEN** the client's page and summary stay, "Al bote" is on the summary, and the host's lobby lists them as "Papo (mirando lo que ganó)"; once they press it their lobby shows and the host's lists plain "Papo"

#### Scenario: The host does not wait
- **GIVEN** a client still on its summary after the host's "Otra vez"
- **WHEN** the host picks "Empezar viaje"
- **THEN** the client goes into the run with its HUD

#### Scenario: Picked after the call
- **GIVEN** a client still on its summary after the host's "Otra vez"
- **WHEN** they choose a keepsake there, press "Al bote", and the run starts
- **THEN** the keepsake is in their bag

#### Scenario: The host closes that lobby
- **GIVEN** a client still on its summary after the host's "Otra vez"
- **WHEN** the host closes the lobby
- **THEN** the summary stays with "Quien hospeda cerró la partida." and no "Al bote"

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
The survivor one-liners SHALL be content: one SURVIVOR_LINES dialogue (`survivor_one_liners.tres`) with one state per route id, a `wrecked` state for whoever came in swimming because what they left on broke, and an `other` state, each line in Spanish with an English translation that keeps the slang and a soft variant where it swears. Every shipped route SHALL have its own state; a route added without lines uses `other`. Lines are picked as death one-liners are ("One-liner picked by the run seed", a player alone in the run included), counting survivors of the same state. The route's name beside the player stays what they left on. Changing a line is a content edit.

#### Scenario: The content check
- **GIVEN** the shipped content
- **WHEN** the content is validated
- **THEN** there are no problems, the survivor lines have a state for each shipped route, `wrecked` and `other`, each with at least 2 lines, every line has Spanish and English of at most 120 characters, and every line that swears has a soft variant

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

#### Scenario: Solo, the raft lost at sea
- **GIVEN** a solo player who left on the raft, lost it on the last crossing and swam in
- **WHEN** the summary shows
- **THEN** their one-liner is one of `wrecked`, and beside their name it still says they left on the raft

#### Scenario: Solo, swimming in again
- **GIVEN** a 1-player offline profile that read `arrival_wrecked_1` in the run before
- **WHEN** another run ends with the player swimming in from a raft that broke
- **THEN** the one-liner is `arrival_wrecked_2`

#### Scenario: Solo, by raft again
- **GIVEN** a 1-player offline profile and eight lines for the raft
- **WHEN** eight runs end with the player in by raft
- **THEN** each summary says another of the eight

#### Scenario: Solo, sent back
- **GIVEN** a 1-player offline run that a cutter ends on the last crossing
- **WHEN** the next run lands by raft with the same seed
- **THEN** the summary says the line the sent-back run would have, since it showed none

### Requirement: No skipping the summary
For 0.8 s after the run summary can first be seen, its buttons SHALL take no press from the keyboard, the gamepad or the mouse: the time begins as the dark over the run's end begins to lift, or as a landing's card gives way to the totals. The focus already sits on the first button and stays there: a direction pressed meanwhile SHALL move neither it nor the list, and presses made meanwhile are dropped, not kept for later. After that, a press made while prizes are still coming out SHALL bring them all out, act on nothing else, and start the 0.8 s again. After that the buttons work as "Restart from the summary" says. The mouse wheel, and a press on the list itself, which holds nothing to press, SHALL move the list at any time: a finger drags it while the prizes come, and that press brings them all out too. Solo and co-op are the same.

#### Scenario: A held A button
- **GIVEN** a solo player, offline, holding the gamepad A button when they die
- **WHEN** the summary shows and they let go of A 0.3 s later
- **THEN** nothing is picked, the summary stays, and "Otra vez" keeps the focus

#### Scenario: After the delay
- **GIVEN** a solo summary shown 1 s ago with every prize out
- **WHEN** the player presses Enter
- **THEN** a fresh solo run starts

#### Scenario: Still in the dark
- **GIVEN** a solo summary that came up 1 s ago under a screen that is still dark
- **WHEN** the player presses Enter, and then pushes the stick to the right as they did when they died
- **THEN** the screen clears, no button is picked, "Otra vez" keeps the focus, and a press made 0.8 s after the dark began to lift works

#### Scenario: Solo, pressing on after the landing card
- **GIVEN** exactly one player offline whose first landing won seven prizes, two of them out so far
- **WHEN** they press A, and A again half a second later
- **THEN** the first press brings the other five out, the second does nothing, and no run starts until they press once more

### Requirement: The landing card
When the party lands at the end of the journey (`IslandTravel.journey_landed`, `landed`), each player who is alive SHALL see the landing card before the run summary: the libreta itself, open on a dark screen, writes that player's days back one entry at a time under their day and mile, down its left leaf and then its right, then, beginning a leaf of its own, a line written on land (the `landing` pool of 9, one the player has not read first; none speaks of the papers, which the ending's own scene has just named), then the answer to that run's promise (the `promise_kept` pool, the same position as the promise). Each entry stays for its reading time (1 s plus 1 s per 15 characters) before the next is written; a press (accept, interact or a click) writes the next at once, except in the first 0.5 s. No time SHALL pass on the card, and no press turn an entry, while the fade of the landing still hides it. After the last entry's reading time and 3 s more, or a press, the card ends and, on a page turned (ui-shell "A run begins and ends on a page turned"), the summary shows with the heading "Llegaste: noventa millas", the libreta listed under the rows, and its 0.8 s press gate starting then. When the ending has a picture, a photo cut from it around whoever stands in it SHALL stand over the line written on land, drawn a pixel for a pixel. An entry with no room under the last one SHALL go whole on the next leaf, and when both are full the leaf SHALL turn to a clean pair; the landing SHALL turn it too when the days have reached the right leaf. No entry is cut and nothing stands under the hint at the screen's foot. The words SHALL be as large as the player asked in the settings, here and on the caption. The longest line of every island, with the landing and the answer, SHALL fit one open pair on the 640×360 screen with normal letters. A player who lived to land before, by their profile, SHALL read, right after the ending's scene and before the first libreta entry, one line of their own about landing again: its own line for each landing from the second to the tenth, then another pool in turn, most of whose lines do not open on the same words; the sizes of the pools that turn once a landing SHALL share no factor, so that no two of them come back together; the summary lists it over the libreta. A landing their party made without them, dead by then, is none of theirs. When the player has read this ending's scene in a run before, one press of Esc or a gamepad's B, except in the first 0.5 s, SHALL leave the card for the summary, and the hint SHALL name that button; on a scene not read before it does nothing. A player who is dead when the party lands sees no card: their summary shows their libreta unfinished. A release by capture from the last island is not a landing.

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

#### Scenario: Solo, landing again
- **GIVEN** exactly one player, offline, whose profile counts one landing
- **WHEN** they land again
- **THEN** after the scene the card says "Segunda vez que llego. Saludé a la playa como a una socia de años, y me viró la cara, como quien te debe dinero.", then reads the libreta back

#### Scenario: Solo, the tenth landing
- **GIVEN** exactly one player, offline, whose profile counts nine landings
- **WHEN** they land again
- **THEN** the card says "Décima vez. El de la gasolinera me hizo una tarjeta: a las diez llegadas, el café va gratis. Sigue aguao."

#### Scenario: Solo, nothing read in the white
- GIVEN a 1-player offline run that lands, its landing fade still covering the screen
- WHEN time passes, or the player presses a key
- THEN the card still shows its first entry with all its reading time, and the key only clears the fade

#### Scenario: The party landed without them once
- **GIVEN** a player whose profile counts one landing, of a run in which they died and a friend arrived
- **WHEN** they land alive for the first time, alone or with others
- **THEN** no such line is read

#### Scenario: Solo, an ending read before
- **GIVEN** exactly one player, offline, who has read the ending "Solo"
- **WHEN** they land alone again and press Esc on its first page
- **THEN** the summary shows at once, with the whole libreta in it

#### Scenario: A new ending
- **GIVEN** a player whose run ends on a scene they have never read
- **WHEN** they press Esc
- **THEN** the card goes on, and accept, interact or a click still write the next page

#### Scenario: One player lands and sees the photo
- **GIVEN** one offline player who lands after five islands with a line each
- **WHEN** the card writes the line on land
- **THEN** the five days stand on the left leaf, and the right one shows the ending's photo with that player in it, the line under it and then the promise's answer

#### Scenario: More days than a leaf holds
- **GIVEN** a libreta whose days have reached the right leaf
- **WHEN** the line on land is written
- **THEN** the leaf turns, and the photo, the line and the answer stand on a clean pair

#### Scenario: Large letters
- **GIVEN** the large letters chosen in the settings
- **WHEN** a player lands
- **THEN** the caption and the libreta are written large, the caption stays in the lower half of the screen, and every entry on show is whole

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
Each player SHALL have a level in Pesca, Construcción, Medicina and Navegación that grows with use during one run. Levels follow an XP table in `practica_tuning.tres` (10, 30, 60, 100, 150 XP for levels 1 to 5). A skill of the player's background SHALL start at level 1 and stop at 5; any other SHALL start at 0 and stop at 3, unless a lesson made it one of the player's own for the rest of the run ("A skill taught by a lesson"), and XP SHALL NOT pass the cap's XP. A skill that carries XP from earlier runs starts at the level that XP gives, when it is higher ("Experiencia carry-over"). Solo: the same for one offline player.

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
Each level SHALL give a modest, data-set share: Construcción 7% faster bench, build and mend work and every other repair hold, multiplied with the recipe's background multiplier and the oficio's work factor (a Mecánico: 2.14 times at level 1, 2.70 at level 5); Pesca 8% shorter net cast and 8% better odds for bait that player puts in la nasa; Medicina 8% more health from an item tagged medicine; Navegación divides the energy lost when thrown into the water on a crossing by 1 + 8%. Solo: the same.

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
The player who gains a level SHALL read one line on the HUD's notice row for 5 s, on their own peer only: "Le vas cogiendo la vuelta: <skill> <level>", or at their last level "Ya eres {un bárbaro|una bárbara}: <skill> <level>" (la-ultima-lectura: what a run carries over stops short of that level, so many a run reads it again, each time in the next of its two ways or more), with the skill in standard menu Spanish, and after it what the levels give now, worked out from the numbers the game uses: how much faster they fish or work, how much more their remedies heal, that falling overboard tires them less, or, on the rise that reaches the level that holds the course (a lesson may lift past it), for whoever does not hold it by their trade already, that the Gulf Stream no longer pushes them off it; the levels after it say what they give, as the others. It SHALL fit the notice's two rows at both letter sizes in both languages. A level comes in the middle of a mend or a landing: a line that the row dropped before it was read SHALL be said again, whole, as soon as the row is free and the player has nothing else to read (la-ultima-lectura). A starting level and the state a joiner receives show no line. The run menu SHALL show one row with the local player's four levels, at most 240 px wide. Solo: the same.

#### Scenario: Solo, the line and the row
- **GIVEN** one offline Pescador who reaches Construcción 1
- **WHEN** the HUD is read and the run menu opened
- **THEN** the notice row reads "Le vas cogiendo la vuelta: Construcción 1. Trabajas un 7% más rápido." and the menu's row "Pes 1 · Con 1 · Med 0 · Nav 0"

#### Scenario: Solo, a danger over the line
- **GIVEN** one offline player a second into the line of a new level
- **WHEN** a danger takes the row for 4 s
- **THEN** the level's line comes back whole after it, once

#### Scenario: Somebody else's level
- **GIVEN** a host and a client
- **WHEN** the host's player gains a level
- **THEN** the client's notice row shows no line for it

#### Scenario: Navigation holds the course
- **GIVEN** one offline Pescador with Navegación 1
- **WHEN** they reach Navegación 2
- **THEN** the notice says the Gulf Stream no longer pushes them off course

#### Scenario: Solo, the level after it
- **GIVEN** one offline player with Navegación 2
- **WHEN** they reach Navegación 3
- **THEN** the notice says that falling overboard tires them less, and nothing about the Gulf Stream

#### Scenario: Solo, a lesson that jumps
- **GIVEN** one offline Pescador with Navegación 1
- **WHEN** a lesson takes them to Navegación 3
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
At the run's end every peer SHALL know each companion met as arrived, died, left behind, or still with a party that never landed. A companion who reached land counts as a survivor beside the living players. *Todos* SHALL play when there are two or more survivors, at least one companion was met, none was lost and no player died or left. *Solo* still comes first for one survivor. The summary SHALL count arrived companions as saved and every other met companion as lost, but for one who asked to stay and did ("A companion who stayed"). A slot line in an ending scene SHALL become the lines of each companion whose ending role fills that slot in that ending for its fate, and nothing when none does: Papo arrived is last off the boat in *Todos*, and Papo lost puts his flask on the empty chair in *Los que llegamos*. A role that names conditions SHALL fill only while they hold against the run's flags. An NPC that never joined the party SHALL fill a role only when the role is for any end state and names conditions that hold (Caridad's lamp). In a slot whoever never joined SHALL speak before the companions, each group in id order, so that nobody who only waved comes after El Chino's last word.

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

#### Scenario: Solo, the last word
- **GIVEN** one offline player who helped the other balseros and lands with El Chino
- **WHEN** *Todos* plays
- **THEN** the balseros' line comes among the credits before El Chino's, and his "Fin de la transmisión." is the last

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
Each landing ending (*Todos*, *Los que llegamos*, *Solo*) SHALL say the vessel the party landed in: a `vessel` slot in its scene becomes the scene's line for that vessel kind (raft, boat, turtle, swimmers, the dolphin pod), or a line that names no vessel when the kind has no line or no vessel is known. The vessel is that of the route most living survivors left by, the first survivor's on a tie. The sail and the Gulf Stream land as a raft; the fishing boat and the wreck as a boat. A vessel that was broken when the crossing ended SHALL land its party as swimmers, in the line and in the ending's picture; of boards, when more than half of those who left on them came in without theirs. Only the raft's lines speak of a raft.

#### Scenario: Solo, in on the dolphins
- **GIVEN** one offline player who left the last island with the dolphins and lands alive
- **WHEN** the ending plays
- **THEN** it is *Solo*, and its second page tells the dolphins letting them go, with no raft in it

#### Scenario: Most of the party decides
- **GIVEN** three survivors, two who came with the dolphins and one on the raft
- **WHEN** the ending plays
- **THEN** it tells the dolphins

#### Scenario: Solo, the raft lost at sea
- **GIVEN** one offline player whose raft fell apart on the last crossing and who swam in
- **WHEN** the ending plays
- **THEN** it is *Solo*, it tells them coming out of the water, and no raft is told or drawn on the beach

### Requirement: A loss line only after a loss
A `loss` slot in an ending scene SHALL show the scene's loss lines only when someone was lost: a player dead or gone, or a companion met who neither arrived nor stayed of his own will. *Los que llegamos* sets its empty chair there; *Solo* counts heads there for the last of a party.

#### Scenario: Two who both made it
- **GIVEN** two players who land, no companion met and nobody dead
- **WHEN** the ending plays
- **THEN** it is *Los que llegamos*, with no empty chair

#### Scenario: The last of a party
- **GIVEN** a 4-player run whose last living player lands alone after 3 drowned
- **WHEN** the ending plays
- **THEN** it is *Solo*, and after the vessel's line they count heads and get one

#### Scenario: Solo, and Tomás stayed on the last cay
- **GIVEN** one offline player whose only companion, Tomás, asked to stay on the last cay and did
- **WHEN** the ending plays, in any of its tellings
- **THEN** Tomás waves goodbye, and no line speaks of somebody missing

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
An `UNLOCK_KEEPSAKE` effect SHALL set the run flag `keepsake_<keepsake id>`. When a run ends, every peer SHALL open in its own profile, for good, each keepsake that a run flag of that form names and that the profile does not hold yet, and name it on the summary like any keepsake opened at that run's end; an id that is no keepsake opens nothing. The keepsake's own unlock still opens it too. The *Nudo del pescador* SHALL open after three crossings on the raft (under the tarp sail and on the Gulf Stream too) or when the party hands Ramón his son's photo. Solo: the one player's profile opens it.

#### Scenario: Solo, the photo opens the knot
- **GIVEN** a 1-player offline run that handed Ramón the photo, on a profile without the knot
- **WHEN** the run ends
- **THEN** the profile holds `nudo_pescador` and the summary names "Nudo del pescador"

#### Scenario: Every player of the party
- **GIVEN** a host and a client whose party handed Ramón the photo (with 1 player it is that player's profile)
- **WHEN** the run ends
- **THEN** both profiles hold the knot

#### Scenario: Solo, under sail
- **GIVEN** a 1-player offline profile with one crossing on the plain raft, one under the tarp sail and four on the turtle
- **WHEN** a run ends that crossed on the Gulf Stream
- **THEN** the profile holds `nudo_pescador`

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
A run whose ending has a picture SHALL show it behind that ending's scene: a drawn place seen from above in the game's own ground art, at the hour the ending names, with the props its data lists. *Todos* SHALL show the party walking up a beach at dawn from the vessel they landed in; *Los que llegamos* the survivors at the root of a pier in the morning beside a row of chairs; *Solo* the lone survivor at a pay phone at dusk with a trail of footprints from the waterline; *Devuelto* the party crouched on the cutter's deck at night, a coast guard standing over them and the coast's lights behind; *El Niño* the kid at the waterline at sunrise with the others behind him. A prop tied to a vessel SHALL show only when the party landed in that vessel, and a prop tied to a run flag only while that flag holds (the galleguito, `galleguito_a_bordo`). The scene's pages SHALL be written on a caption card low on the picture, like subtitles, its first page (the title) as the caption's heading and its last two lines on show, keeping to the lower half of the screen so the people stay in view; after a landing, once the scene's pages are written, the picture SHALL darken under the shade and the libreta SHALL be read back as "The landing card" says. Reading times, presses and the end of the card SHALL be as before. The picture SHALL be drawing only, made on each peer from its own summary and never sent. An ending with no picture SHALL play the card as before. Solo: the picture works with one player and needs no teammate.

#### Scenario: Solo, a lone balsero lands
- **GIVEN** one offline player whose final crossing ends with them alive
- **WHEN** the summary shows
- **THEN** the *Solo* picture is behind the card with exactly one figure drawn in that player's look, at the pay phone, and the caption's heading is "Solo."

#### Scenario: The libreta after the picture
- **GIVEN** that landing card, with the scene's pages written
- **WHEN** the first libreta entry is written
- **THEN** the caption hides, the shade darkens over the picture and the open libreta shows the entry

#### Scenario: Devuelto
- **GIVEN** one offline player whose raft the cutter rams on the final crossing
- **WHEN** the summary shows
- **THEN** the *Devuelto* picture is behind the caption with that player crouched on the deck, and the card ends after the scene's pages

#### Scenario: The galleguito rode the last crossing
- **GIVEN** a landing in *Todos* with the flag `galleguito_a_bordo` set
- **WHEN** the picture is drawn
- **THEN** the gull stands on the sand ahead of the party; without the flag there is no gull

### Requirement: Who stands in the picture
The picture SHALL draw the living players, in the summary's order, each in their own look (their slot's clothing and their *pinta*), then the companions who arrived, in NPC id order, each in their NPC look; a companion with no look SHALL be left out rather than drawn as anyone else. The companion whose NPC names the ending as its arrival ending (Yunior in *El Niño*) SHALL stand at the picture's lead spot when it has one. In a picture with chairs (*Los que llegamos*), there SHALL be one empty chair for each loss: one for each lost companion (any fate but arrived or stayed), with what their empty-chair role leaves on it (Papo's dented flask, Dayana's aloe, Alfredo's pills, Marisol's coconut, Ramón's son's photo, El Chino's internet card, Tomás's straw hat, Yusnavy's baseball), then one plain chair for each dead player. Every peer SHALL draw the same people in the same places.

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
Every ending scene but *Los que se quedan* SHALL give Caridad a line among its credits while the run flag `caridad_lamp` is set, whether or not anyone met her this run: in *Todos* she puts the lamp out at dawn because the whole raft passed; in *Los que llegamos* she leaves it burning in case someone is still out; in *Solo* she watches one light cross; in *Devuelto* she lights it again the next night; in *El Niño* she tells the lamp a child passed. Her credits line comes before El Chino's narration in *Todos* (whoever never joined speaks first). While `caridad_carta` is also set, the scenes of a landing SHALL add the letter's line after hers: read aloud at Octavio's grave when `caridad_verdad` is set, kept by a neighbour of the house where he lived otherwise; *Devuelto* says the letter came back dry in its plastic. Without `caridad_lamp` no line of hers shows. Solo: the same lines; *Solo* is the scene a lone survivor gets.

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
Each install SHALL keep its last 100 runs, newest first, in its profile: run number, islands reached, days, whether the party landed, how the run ended, and the ending its player read, if any. Each entry SHALL also keep, when known, the time it ended (UTC seconds), the game's version, the player's oficio, how many players the summary listed, the Experiencia level it was played at, how many seconds it lasted and the furthest mile the party got to. A run with an ending SHALL be listed by the ending's name, and a landing the player lived to see SHALL say how long it took, but for a row beside the keepsakes that would take a second line for it. The Recuerdos page SHALL show the last 7, or as many of them as fit beside the keepsakes with every line whole (ui-shell "The logbook fills its page"), and always at least the newest. A malformed entry in the file SHALL be dropped, not shown; a malformed detail SHALL be left out and its run kept. Solo and co-op log the same way; nothing is synced between peers.

#### Scenario: Solo run logged
- GIVEN exactly one player offline
- WHEN a run that reached island 3 on day 2 ends with the player drowned
- THEN the Recuerdos page's Bitácora shows that run first, with island 3, day 2 and the cause

#### Scenario: Log bound
- GIVEN a profile with 100 logged runs
- WHEN another run ends
- THEN the profile still holds 100, and the oldest is gone

#### Scenario: A landing is listed by its ending
- **GIVEN** exactly one player offline whose fifth run landed alone on day 4, after 41 minutes and 20 seconds
- **WHEN** the Recuerdos page shows
- **THEN** the Bitácora's first line reads "5 · Solo, día 4 · 41:20"

#### Scenario: What later versions will ask
- **GIVEN** exactly one player offline, a *Pescador* at Experiencia level 2
- **WHEN** their run ends at mile 13 after 12 minutes and 35 seconds
- **THEN** its entry holds the time, the game's version, `pescador`, 1 player, level 2, 755 seconds and mile 13

### Requirement: The between-runs layer is held to a measured band
The run bot's table SHALL measure difficulty with a careful player who knows only what it has seen (`--policies=attentive --sight=11`), over run seeds 1 to 20, solo and with four players. With nothing carried between runs that player SHALL win 35% to 55% of runs; at Experiencia level 0 with every keepsake opened (the Medalla and the Nudo chosen), every skill carried to its cap and every boost at its top rank (`--meta=0`) it SHALL win at most 65%. The novice SHALL win at most 15% with nothing carried. The novice who carries everything at the top Experiencia level, alone (`--policies=novice --party=1 --meta`), SHALL win 35% to 55% (owner, 2026-12-22): the levels exist for that player. A change to the reefs, the sea, the norte or the last island is measured on that row too. A result within noise of a band's edge is judged over more seeds, not retuned. The permanent layer is held to that band by these numbers: carried skill XP never lifts a skill past level 2 (`experiencia_tuning.tres` `carry_cap_level`), the Nudo del pescador cuts rock and debris damage to the raft by 15%, and Vaso de agua, Soga and Cuero curtido have one rank each (Aguante two, Chispa one). The levels between are not held to a win rate: a level is gained per lost run and two are lost per landing, so a player settles where they land about one run in three. With exactly 1 player the same holds.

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
Every ending scene but *Los que se quedan* SHALL hold a `wave` slot right after its title, which Tomás stayed SHALL fill with his wave from the last cay. Arrived, he SHALL fill *Todos*' `beach` and *Los que llegamos*' `pier`; died or left behind, *Los que llegamos*' `empty_chair` with his straw hat. With nobody filling it, a slot SHALL add no page.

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
Each install SHALL keep the endings whose scene its player has read, in `user://perfil.cfg`. A player who died before the party landed reads none. The Recuerdos page SHALL list every ending: a read one by its name, any other as "¿?", each with one line on how it is reached, which asks for no more than the ending does: *Todos* asks for the companions who came along, never for people met and left where they were. The run summary SHALL name an ending read for the first time, and how many of them are read; one read before is not named again. An ending's name and hint are read from its dialogue file. Nothing is synced between peers.

#### Scenario: A first landing alone
- **GIVEN** a new profile and exactly one player offline
- **WHEN** the player lands with nobody
- **THEN** the summary reads "Final nuevo: Solo. Llevas 1 de 6."

#### Scenario: A second one the same
- **GIVEN** the same player, who lands alone again
- **WHEN** the summary shows
- **THEN** it does not name *Solo*, and "Finales" still counts 1 of 6

#### Scenario: An ending not read
- **GIVEN** a profile that has read only *Solo*
- **WHEN** the player turns the Recuerdos page to "Finales"
- **THEN** the other five read "¿?", and each says how it is reached when focused

#### Scenario: Dead before the landing
- **GIVEN** a party of 2 in which the client died and the host lands
- **WHEN** the summaries show
- **THEN** the host's profile keeps the ending and the client's does not

#### Scenario: Solo, somebody met and not asked along
- **GIVEN** exactly one player offline who met Papo, brought Dayana and lands with her alive
- **WHEN** the ending is picked
- **THEN** it is *Todos*, as its line says: "Encuentra gente por los cayos, ningún chama, y llega con to' los que se montaron contigo, sin perder a nadie."

### Requirement: The closest thing to win
The run summary SHALL show one thing to try next on a plate of its own between its list and its buttons (on a phone, beside the buttons at its foot), whole and in view whatever the list holds and wherever it is scrolled: the closed keepsake whose count is furthest along, with that count, where a keepsake or an ending that is somebody's counts as half way for three runs, from the one in which the player first met that person; with none begun, whatever is in turn among the closed keepsakes, the unread endings and, from island 3 on, a cay the player has stood on that has a way off they have never used: any such way off, another one each turn while what is left stays the same, and named on any of the cays it stands on that they know, so that each of them has its day; one the player uses in the run under way gives its place in the libreta to the next, and no other changes what the libreta asks for. The turn is kept in the profile and moves by one each run, once all that the run won is known and once however many windows or summaries of this install close that run, so none is skipped when another is won, and it waits while something begun is named; a thing a run named and then won before it closed for good gives its turn to the next, so winning it is never why the next run names again what this one ended on. A way off that does not stand on that cay in every run SHALL be said to be there sometimes. Where it takes no more than two rows (three on a phone's summary), the plate, there and on the title, SHALL say more: after a keepsake's hint what the keepsake does, and of a way off its own hint ("What has been seen") in place of "y no la has probao". The hint of a keepsake or of an ending that names a cay SHALL give its mile. What asks for a loss or comes by itself (the endings *Devuelto* and *Los que llegamos*, and once the player has landed the *Medalla de la Caridad* and the galleguito's feather) SHALL be named only when nothing else is left. With nothing left, no plate. Until an install's first landing it SHALL name only what the player has got far enough to try: each keepsake says from which island (its data), and what asks for a landing waits for one; with nothing in reach, the nearest. A keepsake is announced as "un recuerdo"; a player who has read no ending reads "un final", the others "otro final". The Recuerdos page SHALL show the count of a closed keepsake that is begun. Looks left to win are never named.

#### Scenario: Two crossings of three
- **GIVEN** exactly one player offline who has crossed twice by raft, with Nudo del pescador closed
- **WHEN** the run ends
- **THEN** the plate over the summary's buttons reads "Pa' la próxima, un recuerdo: Nudo del pescador." and "(2 de 3)"

#### Scenario: Solo, a run that won a lot
- **GIVEN** exactly one player offline whose run won eight prizes
- **WHEN** the summary shows
- **THEN** the plate is whole on the screen, over the buttons, and stays there while the list scrolls

#### Scenario: Nothing left
- **GIVEN** a profile with every keepsake open and every ending read and every way off used
- **WHEN** a run ends
- **THEN** the summary has no such plate

#### Scenario: Solo, a beginner
- **GIVEN** exactly one player offline who never got past island 2, with only *Foto de la familia* open
- **WHEN** their runs end, one after another
- **THEN** the line names three raft crossings, getting up after a fall or the coast guard, and never a shark, the storm key, a landing or an ending

#### Scenario: Solo, all in reach already open
- **GIVEN** the same player with those three open too
- **WHEN** a run ends
- **THEN** the line names *Cuchillo del abuelo*, the nearest of the rest

#### Scenario: Solo, nothing skipped
- **GIVEN** exactly one player offline who has landed once and wins a keepsake or an ending every other run
- **WHEN** their next eight runs end
- **THEN** each thing still left to win that does not ask for a loss has been named, and none twice in a row

#### Scenario: Solo, somebody met
- **GIVEN** exactly one player offline who has landed and has just met Yusnavy for the first time, with nothing begun by count
- **WHEN** the run ends
- **THEN** the line names *Pelota firmada* and says who Yusnavy is, on which cay and by which miles, and what the ball does

#### Scenario: Solo, a winner
- **GIVEN** exactly one player offline who has landed, with endings and keepsakes left
- **WHEN** their next thirty runs end
- **THEN** no line sends them to be caught, to leave somebody behind or to fall

#### Scenario: Three friends who landed together
- **GIVEN** a party of three who have just landed, with the lone landing (*Solo*) in turn
- **WHEN** the run ends
- **THEN** the line says "Llega por tu cuenta: ni socios ni gente de los cayos, sin nadie que te discuta el rumbo.", a run made without friends, and not that the others should be missing

#### Scenario: Solo, another way off
- **GIVEN** exactly one player offline who has reached island 3, with every keepsake open and every ending read, who has only ever left by raft
- **WHEN** a run ends
- **THEN** the line is "Pa' la próxima: en el banco de arena hay otra manera de salir. Con algo pa' mirar lejos y el día claro, hay quien se tira al agua y no espera ni por la balsa.", or the same of another cay they know

#### Scenario: Solo, every way off has its day
- **GIVEN** exactly one player offline who has stood on every cay and only ever left by raft, with nothing else left to win
- **WHEN** their next four hundred runs end
- **THEN** every way off that has a hint and stands on some cay has been named, each on a cay where it stands (the guard's dinghy, which waits on none, never is)
- **AND** no two runs in a row name the same one, none of them being used meanwhile

#### Scenario: Solo, a way off that comes and goes
- **GIVEN** the same player, who has used every way off that always stands
- **WHEN** a run ends
- **THEN** the line says "en el cayo del arrecife hay veces que aparece otra manera de salir", or the same of another cay they know

#### Scenario: A guest paid twice for one run
- **GIVEN** a guest whose run was counted when its host saved it, with the summary naming the feather, and who won it by landing another evening
- **WHEN** that run ends and the next one after it does
- **THEN** the two summaries name two different things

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
A death's row on the run summary SHALL say what the death could have been met with, after "Pa' que no te pase otra vez: " on the reader's own row, or after "Otra vez la misma piedra. A ver si con esto: " when the run before this one, as their log keeps it, ended the same way for them (and, when the tip itself is one they read in an earlier run, "Otra vez la misma piedra. Te lo dije una vez y te lo digo otra: "), and after "Pa' que no te pase a ti: " on anybody else's. The tip is the cause's own in `game/resources/dialogue/death_tips.tres` (kind DEATH_TIPS, one state per cause, in the order they are to be learned), else the creature's counter text (`hint_es`, `hint_en`). It SHALL be the first of the cause's tips the reader has not read in an earlier run, on their own row and on a friend's, and once all were read the one read longest ago, whatever another copy of the game saves meanwhile; a run cut short whose summary never showed taught nothing. Every fixed cause except `removed` and `other`, and every creature that takes health, SHALL have one in Spanish and in English, of at most 160 characters; `thirst` and `drowning` SHALL have at least 6 and `hunger` at least 3. Players who died of the same cause hear it once, on the first of their rows shown. It is text only: each player's screen has their own, it changes no run, it is sent to nobody, and no number of deaths is written. The same with exactly 1 player offline.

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

#### Scenario: Solo, thirst again and again
- **GIVEN** a 1-player offline profile and six tips for `thirst`
- **WHEN** seven runs in a row end by thirst
- **THEN** the first six summaries give the six tips in the file's order and the seventh the first one again
- **AND** the second to the sixth open with "Otra vez la misma piedra. A ver si con esto: ", and the seventh with "Otra vez la misma piedra. Te lo dije una vez y te lo digo otra: "

#### Scenario: Solo, twice by a creature with one thing to say
- **GIVEN** a 1-player offline profile whose last run ended by `raya`, which has only its own counter text, and showed its summary
- **WHEN** the next one ends the same way
- **THEN** the row says that text again, opening with "Otra vez la misma piedra. Te lo dije una vez y te lo digo otra: "

#### Scenario: Solo, another stone
- **GIVEN** a 1-player offline profile whose last run ended by thirst
- **WHEN** the next one ends by drowning
- **THEN** the tip opens with "Pa' que no te pase otra vez: "

#### Scenario: Solo, with another window open
- **GIVEN** a 1-player offline profile that has read every tip for `thirst`, and another copy of the game that saves it during each run
- **WHEN** two runs in a row end by thirst
- **THEN** the second gives another tip than the first

#### Scenario: A dead guest goes back in
- **GIVEN** a guest on a new profile who died of thirst, whose host is lost and opens the run again
- **WHEN** they go straight back in and the run ends
- **THEN** their row gives the first tip for `thirst`, which no summary had shown them

#### Scenario: What happened to a friend
- **GIVEN** a run in which Papo drowned and Yuni died of thirst
- **WHEN** Yuni reads the summary
- **THEN** her own row's tip opens with "Pa' que no te pase otra vez: " and Papo's with "Pa' que no te pase a ti: "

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

What several endings tell alike (the epilogue lines of what the run did, the last pages of a landing, and whoever stayed behind and is told of) SHALL take its turn from how many endings of any kind the host's profile has read, so whoever read it in one ending reads other words in the next, whichever it is.

What each NPC's ending role adds to a scene SHALL be written in at least two ways, in Spanish and in English, each with as many pages. Whoever arrives says nearly the same in every ending, so a scene SHALL take their ways in turn by how many times the host's player had landed with them before this run, in whichever ending: the first way on the first landing, the second on the second, and round again (la-ultima-lectura). It SHALL take the ways of a companion who died or was left behind in turn with its tellings. Nobody SHALL say the same words on two landings running. The host's counts go with the run's state, so every peer, a late joiner included, reads the same words.

The profile SHALL count how many times its player has read each telling of each ending. The next telling of an ending SHALL be the first its player never read and, with all read, the one read the fewest times, the first before the others. An ending that a profile had read before tellings were counted SHALL count as its first telling read once. In co-op every peer, a late joiner included, SHALL read the telling the host's profile has next as the run starts ("Every peer reads the same ending"), and each peer's profile SHALL count the one it read. The ending a run gets does not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the second landing
- **GIVEN** exactly one player, offline, whose profile has read "Solo" once
- **WHEN** they land alone again on the raft
- **THEN** the scene has the same name and as many pages, and every page after the name is in other words

#### Scenario: Solo, another ending
- **GIVEN** exactly one player, offline, whose profile has read "Solo" three times and never "Todos"
- **WHEN** they land with every companion they met
- **THEN** they read the first telling of "Todos"

#### Scenario: Solo, the same car in another ending
- **GIVEN** exactly one player, offline, whose profile has read "Solo" once, with the almendrón aboard
- **WHEN** they land with it again and get "Todos", which they never read
- **THEN** the scene is in its first telling and the car's line in its second

#### Scenario: Solo, landing again with the same companion
- **GIVEN** exactly one player, offline, whose profile has read "Todos" once
- **WHEN** they land with Papo again, in this ending or in another, and nobody was lost
- **THEN** Papo's page is his second way to step ashore

#### Scenario: Two players
- **GIVEN** a host whose profile has read this ending once and a friend on their first run
- **WHEN** they land together
- **THEN** both read its second telling, and the friend's profile counts that one as read and not the first

### Requirement: How far the run got
The run summary SHALL say, under its heading, the furthest mile from Cuba the run got to out of the journey's total, with one remark that weighs it, and draw it on a strip to scale with a flag at the furthest mile of the runs this install played before. The mile is that of the furthest island reached or, further out, of the crossing sailed, finished or not; a landing is the whole journey, and a detour off the journey adds none. The remark is the first that fits: landed (for a player who landed before and lived this one: the first time with people picked up on a cay, the shortest trip so far with the one before it, or else the shortest one to beat), stayed with the family, 20 miles or less from land, the first run, further than ever, the same as the best, 10 miles or less short of the best, and otherwise the best. A trip's length is the one the summary shows; only landings the player lived to see are compared, and a run cut short never is. A shortest trip SHALL sound as a further mile does. The profile SHALL keep the furthest mile, and the Recuerdos page SHALL show it. In co-op the mile is the party's and the best is each player's own. The same with exactly 1 player, offline.

#### Scenario: Solo, a first run
- **GIVEN** one offline player with a new profile who reached island 3 (mile 20)
- **WHEN** they die there and the summary shows
- **THEN** it reads "Milla 20 de 90. Primera marca: ya hay a quién ganarle."

#### Scenario: Solo, further than ever
- **GIVEN** one offline player whose best run got to mile 35
- **WHEN** a run ends at mile 52
- **THEN** the summary reads "Milla 52 de 90. ¡Más lejos que nunca! Antes: 35.", the flag moves to mile 52, and the profile keeps 52

#### Scenario: Solo, a death at sea
- **GIVEN** one offline player halfway through the crossing that leaves island 1
- **WHEN** they drown
- **THEN** the run's mile is halfway between those of islands 1 and 2, while "Islas" still reads 1

#### Scenario: Near land
- **GIVEN** a run that ends at mile 84
- **WHEN** the summary shows
- **THEN** it reads "Milla 84 de 90. ¡A 6 millas de la Yuma!"

#### Scenario: Two players, one dead before the landing
- **GIVEN** a party of two whose first player died on island 5 and whose second lands
- **WHEN** the dead player's summary shows
- **THEN** it reads "Milla 90 de 90. Tu gente llegó. Que te guarden café."

#### Scenario: A profile from before the miles were kept
- **GIVEN** a profile whose furthest island is 4 and that never landed
- **WHEN** it is read
- **THEN** its furthest mile is island 4's, so an equal run is no record

#### Scenario: Solo, a shorter trip
- **GIVEN** one offline player whose shortest landing took 32:40
- **WHEN** they land in 30:08 with nobody new
- **THEN** the summary reads "Milla 90 de 90. ¡Tu viaje más rápido! Antes: 32:40."

#### Scenario: Solo, people first
- **GIVEN** one offline player who has landed twice, never with anybody from the cays
- **WHEN** they land with Papo, in more or less time than before
- **THEN** the summary reads "Milla 90 de 90. ¡Primera vez con gente de los cayos!"

#### Scenario: Solo, a longer one
- **GIVEN** one offline player whose shortest landing took 27:11, who has landed with people
- **WHEN** they land in 35:55
- **THEN** the summary reads "Milla 90 de 90. Tu viaje más rápido sigue siendo el de 27:11."

### Requirement: The kept run names its game
The file of a run kept for later, solo or co-op, SHALL hold the version of the game that wrote it last. A file without one SHALL be read as before.

#### Scenario: Solo, kept and read
- **GIVEN** exactly one player offline who keeps their run and leaves
- **WHEN** the file is read
- **THEN** it holds this game's version

### Requirement: What the run won
The run summary SHALL show, under the reader's own row and the heading "Lo que ganaste", one prize for each thing the run won for this install: its picture (a star when it has none), its name and what it is good for or where it is picked. In order: an ending read for the first time, an oficio, keepsakes, hairs and hats, the plants and the recipes kept for good, the ways off crossed by for the first time (the raft is never one) and the journey's cays reached for the first time, each variant apart (never on an install's first run), both with how many of how many the player has now, and the people met for the first time. The prizes SHALL come out one after another with a sound, or all at once with "Reducir destellos". A run that won nothing SHALL show no heading. Under it, "Para el próximo viaje" SHALL hold the points, the skills that the next run starts with when this run raised any of them ("What a run leaves is not called all of it"), and the level, but for one that was 0 and is 0 (ui-shell, "News on the summary's buttons"); the closest thing to win has a plate of its own ("The closest thing to win"). After the Recuerdos page closes, the points SHALL be the ones left, and a keepsake just won SHALL say whether it still comes along. The album's total SHALL say how many kinds were seen first in this run. In co-op each player reads their own. The secret cay is never named. The same with exactly 1 player, offline.

#### Scenario: Solo, a keepsake won
- **GIVEN** exactly one player offline whose run opens *Pluma de galleguito*
- **WHEN** the summary shows
- **THEN** under "Lo que ganaste" it shows the feather, "Recuerdo nuevo: Pluma de galleguito." and "Las gaviotas no te quitan na' de lo que llevas arriba."

#### Scenario: Solo, a plant for good
- **GIVEN** exactly one player offline whose run named the noni for the first time
- **WHEN** the run ends, landed or not
- **THEN** the summary has the prize "Ya conoces: noni.", and the next run's summary does not

#### Scenario: Four lost at sea
- **GIVEN** a party of four who all died, whose third player opened a keepsake
- **WHEN** that player's summary shows
- **THEN** it lists their own row, "Lo que ganaste", "Para el próximo viaje" and then the other three rows

#### Scenario: Nothing new
- **GIVEN** a profile that carries Construcción 2 and a run that opens nothing and raises no skill
- **WHEN** the summary shows
- **THEN** it has no "Lo que ganaste" and no line about skills

#### Scenario: Solo, points spent on the page
- **GIVEN** a solo player whose summary reads "+3 (tienes 5)"
- **WHEN** they buy Soga for 2 points on the Recuerdos page and come back
- **THEN** the summary reads "Puntos: te quedan 3."

#### Scenario: Solo, a prize left at home
- **GIVEN** a solo player whose summary reads "Recuerdo nuevo: Foto de la familia." and "Ya va en tu bulto."
- **WHEN** they take it out of the bag on the Recuerdos page and come back
- **THEN** the prize reads "Escógelo en Recuerdos."

#### Scenario: Solo, a new way off
- **GIVEN** exactly one player offline who had only left by raft and now rode the turtle
- **WHEN** the summary shows
- **THEN** "Lo que ganaste" reads "Otra manera de salir: la Vieja." and "Van 2 de 15."

### Requirement: What the next run sets out with
"Para el próximo viaje" on the run summary SHALL open with the oficio the next run plays ("Sales de Pescador.", a lone player only, whose "Otra vez" passes no lobby) and the chosen keepsakes ("En tu bulto: Foto de la familia."), and SHALL follow what the player changes from the summary. Once the install has landed, a player whose oficio has never landed SHALL read that ("Ese todavía no ha visto la Yuma."), and one whose oficio has landed SHALL read a line of its own about another oficio that has not, handwritten for each (what it can do that no other can): the one the goal over the buttons asks for, while that is a keepsake won by landing with an oficio ("The closest thing to win"), and otherwise a different one each run; "Tu oficio" then opens on that one and picks nothing. In a party, whose lobby asks for the oficio again, nobody reads the first of the two, and the second goes by the oficio each player has just played. Before a first landing, and with every oficio landed, there is no such line. The first landing of an install with each oficio SHALL be a prize that says how many oficios have not landed yet ("Primera llegada de Pescador."). A party's landing counts for whoever of it died on the way too, and their prize says "Primer viaje de Pescador que llega." The same with exactly 1 player, offline.

#### Scenario: Solo, another oficio
- **GIVEN** exactly one player offline on the summary of a run played as a Pescador
- **WHEN** they pick Mecánico in "Tu oficio"
- **THEN** the summary reads "Sales de Mecánico." and "Otra vez", which has the focus, starts a Mecánico's run

#### Scenario: Solo, the first landing as a Pescador
- **GIVEN** exactly one player offline who had never landed, playing a Pescador, with seven oficios in the game
- **WHEN** the run lands
- **THEN** the summary has the prize "Primera llegada de Pescador." with "Te quedan 6 oficios por pasar al otro lado.", and the next landing as a Pescador has none

#### Scenario: Dead before the others landed
- **GIVEN** a host who lands and a client who drowned on the way, both on new profiles
- **WHEN** the summaries show
- **THEN** the host's prize reads "Primera llegada de" their oficio and the client's "Primer viaje de" theirs "que llega.", and "Tu oficio" marks both as landed

#### Scenario: Solo, an oficio that has never landed
- **GIVEN** exactly one player offline who has landed, only ever as a Pescador, and keeps that oficio
- **WHEN** the summary shows
- **THEN** a line under "Sales de Pescador." names another oficio and what it can do, "Tu oficio" opens on it, and "Otra vez" still starts a Pescador's run

#### Scenario: Solo, the page asks for one oficio
- **GIVEN** exactly one player offline who has landed, never as a Músico, and whose goal is *Casete de son*
- **WHEN** the summary shows
- **THEN** the line under "Sales de Pescador." names the Músico and "Tu oficio" opens on them

#### Scenario: Solo, every oficio landed
- **GIVEN** exactly one player offline who has landed with all seven
- **WHEN** the summary shows
- **THEN** no line names another oficio

### Requirement: What a run leaves counted
At a run's end, however it ends, each install SHALL add to its profile's lifetime counts, once a run each: a landing its own player lived through (`landed_alive`); such a landing with nobody of the party ever taken by the coast guard, freed later or not (`landed_free`); such a landing with no animal killed by the party, nor caught for its meat by hand, in a trap or by kicking in its nest (`landed_clean`; a fish on a line is no such animal); each finished favour (`favour_<quest>`); each feat (`feat_<feat>`), one that drives a creature off only when the party did not kill it later; each choice taken in a set piece (`scene_<piece>_<choice>`); and a dominoes night played until dawn (`scene_dominoes_night`). The counts SHALL be read from the run's flags and the party's kills, so a player who joined later or came back counts the same. Being caught and hunting SHALL stay done when a run kept for another day begins its island again. A name, once released, SHALL NOT change its meaning. Nothing on screen names these counts.

#### Scenario: A quiet landing, alone
- **GIVEN** exactly one player offline who was never caught and killed nothing
- **WHEN** the run lands
- **THEN** the profile counts one landing alive, one free and one clean

#### Scenario: Caught once
- **GIVEN** exactly one player offline, taken by a soldier on island 2
- **WHEN** the run lands
- **THEN** the landing counts as alive and not as free

#### Scenario: A teammate freed in time
- **GIVEN** a party of two, one taken by a soldier and freed by the other
- **WHEN** the run lands
- **THEN** neither player's landing counts as free

#### Scenario: Rammed at sea with a teammate ashore
- **GIVEN** a party of two, one rammed by the cutter and taken while the other is still on the island
- **WHEN** the run lands with both
- **THEN** neither player's landing counts as free

#### Scenario: Meat with no blow
- **GIVEN** exactly one player offline who caught a hutía by hand and struck nothing
- **WHEN** the run lands
- **THEN** the landing counts as alive and not as clean

#### Scenario: Left for later
- **GIVEN** exactly one player offline who was caught and let go, then left the run for later and went on with it
- **WHEN** the run lands
- **THEN** the landing does not count as free

#### Scenario: Driven off, then killed
- **GIVEN** a party that drove El Tigre off and killed it later in the same run
- **WHEN** the run ends
- **THEN** the killing is counted and the driving off is not

#### Scenario: A client who joined later
- **GIVEN** a client who joined after the party was caught and drove El Viejo off
- **WHEN** the run lands
- **THEN** the client's profile counts the same feat as the host's, and no free landing

### Requirement: A guest's own part of a run
A client's profile SHALL keep that player's own part of the run they are in: the libreta, the apuntes, and what was counted toward the profile (crossings, islands, people met, getting up, captures), under the run's seed. It SHALL be written as each island is reached and when the client leaves the run or loses it, and put back once when the client is in a run with that seed again, whether after a dropped connection or in a run the host left for another day. The island they come back to SHALL count once. A client who comes back to their own body SHALL carry what it learned like the others at the run's end. The end of the run SHALL clear it. A lobby, a run with another seed, a solo run and a run this install hosts SHALL neither use nor change it. Nothing of it is sent to anybody.

#### Scenario: A connection that drops
- **GIVEN** a host and two guests who each crossed twice by raft and practised building
- **WHEN** one guest's connection drops, they come back within the 90 s and the run ends
- **THEN** both guests' profiles carry the same skills and the same counts, and the run is counted once

#### Scenario: A line that comes back, all the way to the landing
- **GIVEN** two guests who met the same person, heard the same lines and were taught the same recipe
- **WHEN** one of them loses the host, sees the lost-connection screen, comes back without closing the game, and the party lands
- **THEN** both summaries show the same prizes, the first landing with their oficio among them, and both profiles keep the same skills, recipes, people, lines heard, landings and best mile

#### Scenario: Another day
- **GIVEN** a co-op run on island 2 that its host left for later
- **WHEN** the host goes on with it and the guest comes in from the lobby
- **THEN** the guest's libreta has its pages and their counts are as they left them

#### Scenario: Another run
- **GIVEN** a guest whose profile keeps their part of one run
- **WHEN** they join a run with another seed
- **THEN** that run starts with nothing from the first

#### Scenario: Solo
- **GIVEN** exactly one player offline whose profile keeps their part of a friend's run
- **WHEN** they play a run alone, even one with the same seed
- **THEN** it starts with nothing from the friend's, and the friend's part is still kept

### Requirement: A nickname for each player
The run summary SHALL show under each player's fate one nickname with what it is for, unless they were removed from the run. The host counts what each player does, a lone player's meals, falls into the sea and the alerts in which guards saw them included, and tells every peer, those who join later included; a saved run keeps the counts, and going on with it tells every peer again. Each nickname names one deed and the least of it that is worth telling, and a deed may have several. Of the nicknames whose mark somebody reached, one the host's player had not read when the run began goes first, or, once all were read, the one read longest ago; among equals the one gone farthest past its mark, to whoever went farthest, unless that would leave without any a friend who reached a mark; and none goes to two players. Whoever starved SHALL not be named after how much they ate. A player past no mark gets one of those for nothing in particular, by the same rule from the one the run's seed picks on. Every player SHALL keep the nicknames their summary showed as read. The table is data (`nombretes.tres`), in Spanish and English. It gives no reward. With exactly 1 player it works the same, and nothing is sent.

#### Scenario: Two friends
- **GIVEN** a run in which Yuni threw 14 things that were caught and 4 more that landed on Papo's head, and a host who has read no nickname
- **WHEN** it ends
- **THEN** both screens read "Correo Aéreo: lanzó 14 cosas. Aduana investiga." for Yuni and a line that starts "Cabeza Dura: paró 4 cosas con la cabeza." for Papo

#### Scenario: Both did the same
- **GIVEN** one player who threw 30 things and another who threw 6 and gave away 6, and a host who has read no nickname
- **WHEN** the run ends
- **THEN** the first is "Correo Aéreo" and the second "Manos Llenas"

#### Scenario: Both past the same mark, one past another too
- **GIVEN** Yuni with 14 coconuts and 5 crafts, Papo with 5 coconuts, and a host who has read no nickname
- **WHEN** the run ends
- **THEN** Papo has the nickname for coconuts and Yuni the one for crafts

#### Scenario: A run left for later
- **GIVEN** a host with 20 coconuts and a friend with 9 crafts who leave the run for later and go on with it another day
- **WHEN** it ends
- **THEN** both screens have the same two nicknames, for coconuts and for crafts

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline, who made 5 catches and has read no nickname
- **WHEN** the run ends
- **THEN** their row has a nickname for fishing with the 5

#### Scenario: Solo, the same run again and again
- **GIVEN** a 1-player offline profile whose every run brings down 22 coconuts, makes 9 things and takes 5 bites
- **WHEN** eight runs in a row end
- **THEN** each summary has another nickname, all of them for coconuts, crafts or bites

#### Scenario: Solo, seen by the guards
- **GIVEN** exactly 1 player, offline, whom the boat's light finds and two soldiers then chase
- **WHEN** they are caught
- **THEN** that is once they were seen

#### Scenario: Solo, a short run
- **GIVEN** exactly 1 player, offline, who dies on the third island with 6 coconuts and 4 crafts
- **WHEN** the summary shows
- **THEN** the nickname is for one of the two and not for nothing in particular

#### Scenario: An evening with the same friends
- **GIVEN** a host and a client who play three runs in a row and do nothing much
- **WHEN** each summary shows
- **THEN** both screens have the same two nicknames, none of them read in an earlier one

### Requirement: The furthest mile goes with the run
A kept run, solo or co-op, SHALL hold the furthest mile it got to, a crossing cut short included, and going on with it SHALL count from there: the summary's mile ("How far the run got") is never less than one the run had sailed before it was left. The host SHALL tell the mile to whoever joins, or comes back, so every player's summary shows the same one, and a crossing SHALL sail no further once the run is over. A run kept before SHALL still load, counting from its islands alone. Only a run that landed SHALL read the last mile. The same with exactly 1 player, offline.

#### Scenario: Solo, sent back and then left for later
- **GIVEN** one offline player whom the cutter sent back from mile 40 to an island at mile 28
- **WHEN** they leave the run for later, go on with it another day and die on that island
- **THEN** the summary reads mile 40

#### Scenario: The last crossing cut short
- **GIVEN** one offline player at 98 of 100 of the last crossing
- **WHEN** they close the game, go on with the run and die on the last island
- **THEN** the summary reads mile 89 of 90

#### Scenario: A friend who comes back
- **GIVEN** a host and a guest whose party had sailed to mile 40 and was sent back
- **WHEN** the guest's line falls and they join again
- **THEN** both summaries read the same mile

### Requirement: What has been seen
The profile SHALL count the cays a player's party stood on by variant, the opening island included, and the ways off they crossed alive by. What there is to see SHALL come from the journey, its chains, its islands and the routes; routes with one name are one way off. A cay counted only by family, by a version before this, SHALL read as its standard. A cay not seen SHALL say at which miles it may stand, and that it is chosen at a fork when each of its places is one, or that a cay the player knows has another face. A way off not used SHALL name a cay the player knows that offers it (one where it stands in every run first; of any other it SHALL say that it is there sometimes), or else the mile of the first that does, and then what to look for, in its own words from its data, never its name. The prize for people met for the first time SHALL say how many of how many the player has met now, and that count, like the ones of new cays and of new ways off, SHALL have other words in each third of the way and with all of them. The secret cay SHALL be on no list, in no total and never named. A guest SHALL count the host's island only. The same with exactly 1 player, offline.

#### Scenario: Solo, the lighthouse's other face
- **GIVEN** exactly one player offline who has been at the lighthouse and never at the dark one
- **WHEN** they read the dark lighthouse's row
- **THEN** it says "Donde viste el cayo del faro hay veces que encuentras otra cosa.", and no name

#### Scenario: Solo, a way off a known cay
- **GIVEN** the same player, who left the lighthouse by raft
- **WHEN** they read the rowboat's row
- **THEN** it says "En el cayo del faro hay otra manera de salir. En el muelle queda algo lleno de agua de lluvia que todavía flota. Le falta con qué remar."

#### Scenario: A profile from before
- **GIVEN** a profile that counted three visits to the lighthouse by family alone
- **WHEN** the page opens
- **THEN** *El cayo del faro* reads "Pasaste por ahí 3 veces." and the dark one is not seen

#### Scenario: A guest on the twin bars
- **GIVEN** a host whose run opens on the twin bars and a guest who joins it
- **WHEN** both are in the run
- **THEN** each has counted the twin bars once, and the guest has not counted the crescent it built while waiting

#### Scenario: The secret cay
- **WHEN** a run ends on the secret cay
- **THEN** no list, total or prize mentions it

#### Scenario: Solo, somebody new
- **GIVEN** exactly one player offline who has met six people in earlier runs
- **WHEN** a run in which they met Marisol ends
- **THEN** the summary's prize reads "Gente nueva: Marisol." and "Llevas 7 de 25. Se van a acordar de ti, pa' bien o pa' mal."

#### Scenario: Solo, everybody
- **GIVEN** exactly one player offline who has met everybody but Marisol
- **WHEN** a run in which they met Marisol ends
- **THEN** the prize says "Ya conoces a to' el mundo. Ahora te toca colar el café." and sounds as the last of its kind, like the last cay

#### Scenario: Solo, further on
- **GIVEN** exactly one player offline who has seen four of eighteen cays
- **WHEN** a run in which they first stood on three more ends, and later one that brings the count to thirteen
- **THEN** the first says "Van 7 de 18. Hay quien da clases de geografía con menos." and the second "Van 13 de 18. Los que faltan ya se enteraron de que vienes."

### Requirement: The heads to win are read ahead
The hairs and hats an install can win SHALL be read one at a time while no run is on screen, so that neither the end of a run nor "Tu pinta" waits for all of them. When they are needed sooner, the rest SHALL be read then, and the list SHALL be the same either way.

#### Scenario: A run ends soon after the game opens
- **WHEN** a solo run ends before every part was read
- **THEN** the summary names the same heads won as if they all had been

### Requirement: Whose level counts
Under what a level eases and how a run moves it, the Recuerdos page SHALL say that in somebody else's run the host's help counts. It fits the page at every level, in both languages. A lone player reads the same page.

#### Scenario: Solo, reading the page
- **GIVEN** exactly one player offline at level 0, 3 or 8
- **WHEN** the Recuerdos page opens
- **THEN** the level's lines end with "En partida ajena cuenta la ayuda de quien hospeda.", and the whole page is inside the view

### Requirement: A landing without you
What an install counts of its landings is runs, and its words SHALL say so: the Recuerdos record ("Llegaron: 4"), the oficio window, which speaks of the oficio and never of the player ("Este ya vio la Yuma 2 veces.") and the prize of the first landing with an oficio, which for a player who died before their people landed reads "Primer viaje de Pescador que llega." and for one who landed "Primera llegada de Pescador.". What counts does not change.

#### Scenario: Dead on the way
- **GIVEN** a party of two whose first player, a Pescador, died on island 5 and whose second lands, the first landing of that install as a Pescador
- **WHEN** the first player's summary shows
- **THEN** the prize reads "Primer viaje de Pescador que llega."

#### Scenario: Solo, alive
- **GIVEN** exactly one player offline, a Pescador, on an install that never landed as one
- **WHEN** they land
- **THEN** the prize reads "Primera llegada de Pescador."

### Requirement: A run that goes on without its player
When a client loses the host in a run or leaves it ("Salir de la partida", "Salir" on the window of a host's call, the window closed on a computer, a way back into the run that nobody answers), when its host leaves the run for later, or when a host or a lone player gives it up ("Abandonar viaje"), and the party has reached the second island or that player is dead, what the run was worth to them SHALL be counted in their profile at once, as it stands: points, counts, carried skills, recipes, keepsakes, the album, the mile and the log, as at a run's end. It names no ending and moves no Experiencia level. On their way to the title the summary SHALL show it, with the points they have by then, no line about the way off, and no companion lost who was still travelling. Whoever is alive reads "Sigue de viaje", but for the player who left and, in a run given up, everybody, on the guests' summaries too: "Llegó hasta aquí". For a player who was alive the heading and the log SHALL say why, and so does the heading for one who had died, where the run may go on (their log says what killed them; for a run given up they read "Fin del viaje"):

| | Heading | Log |
| --- | --- | --- |
| The line fell | "Se cayó la conexión" | "se cayó la conexión" |
| They left | "Hasta aquí por hoy" | "lo dejaste ahí" |
| The host left it for later | "Hasta aquí por hoy" | "quedó pa' otro día" |
| They gave it up | "Aquí lo dejaste" | "lo dejaste ahí" |
| The host gave it up | "Hasta aquí llegó el viaje" | "quien hospeda lo dejó ahí" |

A run given up is over, for its host and for the guests who were told ("The host calls a run off"): no later run takes its count's place, whatever its seed. After any other of these, should the same player be in the same run (its seed) again when it closes, for good or cut short again, that count SHALL take the place of the first: one run in the log and in the number of runs, each island paid once (the points a full bank had no room for are not paid, so they are still owed), each count added once, each person met once, and the mile weighed against the runs before it. What was learned SHALL be carried once: in the body that was counted, the run's XP is weighed whole and what was paid is taken off; a new body (the first one's 90 s were over) sets out with what the first had learned, and what it learns is added. The same SHALL hold for a guest and a host that share one computer's profile, where a run the host gave up SHALL stay over whatever the guest's window counts of it after. When the first count's summary was never shown and the game has stayed open since, the later one SHALL tell its prizes, points and skills with its own (after a closed window it tells only what is new, and what the first one opened is in Recuerdos).

In another run they set out with what this one left them. A player who was alive on the first island has nothing to count and goes to the title. For the host and for a lone player, a run left for later or whose window was closed is not one of these: it waits for them, and counts when it ends; but one that has no file, because another window's run is in it, counts as given up when its window closes. A profile that could not be saved SHALL be saved once more when the summary is left and before its player goes into a run again; a count the disk never took was not paid, and that run's end pays and tells all of it. A guest SHALL be paid however the host goes: a crash, a lost line, "Abandonar viaje", "Guardar y salir" or a closed window. Giving a run up while the word that it is kept is still on its way SHALL show its summary like any other. The summary of a run a lone player gave up SHALL have "Otra vez", as after a death; a host's has only the way home. Nobody SHALL be paid twice for one of these, whoever leaves first.

A phone may end a game that is out of sight without telling it: a guest whose game goes that way has nothing counted then. What they had when they reached the last island is kept for them, and the run counts once they are in it again; on a phone "Salir de la partida" is what counts it at once.

#### Scenario: The host's game crashes
- **GIVEN** a host and a guest on the second island, the guest with two raft crossings counted
- **WHEN** the host's game is gone
- **THEN** the guest's profile has one more run, the points of two islands and the two crossings, and "Volver" shows the summary

#### Scenario: The host goes home
- **GIVEN** the same two on the second island
- **WHEN** the host gives the run up, or closes the window
- **THEN** the guest's profile has the run and the points of two islands, as if the host's game had crashed

#### Scenario: What the friend of a host who gave up reads
- **GIVEN** those two on the second island
- **WHEN** the host confirms "Abandonar" and the guest picks "Volver"
- **THEN** the guest's summary is headed "Hasta aquí llegó el viaje" and says "Quien hospeda lo dio por terminado. Lo que ganaste es tuyo.", nobody on it is still on the way, and the log says "quien hospeda lo dejó ahí"

#### Scenario: The run goes on another day
- **GIVEN** that guest, and a host who opens the run again
- **WHEN** the guest comes in, the party reaches the third island and the run ends
- **THEN** the guest's log has one entry for that run with three islands, the points of three islands in all, and every crossing counted once

#### Scenario: Going straight back
- **GIVEN** a guest on the host-lost screen on the second island
- **WHEN** they pick "Volver a entrar", get into the run again and it ends
- **THEN** their profile counts one run, and its summary tells the points of every island and whoever they met before the host was lost

#### Scenario: No way back
- **GIVEN** that guest, whose host is gone for good
- **WHEN** "Volver a entrar" cannot connect and they pick "Volver" on the join screen
- **THEN** the summary shows and the run counts, as if they had not tried

#### Scenario: Another body in the same run
- **GIVEN** a guest who had learned some Construcción and a recipe, whose own line fell for longer than the 90 s
- **WHEN** they get into the run again, learn 20 XP more and the run is lost
- **THEN** they set out with what the first body left them, and the next run starts with that and half of the 20, and the recipe

#### Scenario: Another run instead
- **GIVEN** a guest on the host-lost screen, whose host opens a new run
- **WHEN** "Volver a entrar" takes them into it
- **THEN** their player sets out with the skills the lost run left, and both runs count

#### Scenario: Dead, and the window closed
- **GIVEN** a guest on a computer whose player died on the second island while the others play on
- **WHEN** they close the window
- **THEN** their profile has the run, the points of two islands and what killed them

#### Scenario: A guest who leaves on their feet
- **GIVEN** a guest alive on the second island with 40 XP of Construcción
- **WHEN** they pick "Salir de la partida" and "Salir"
- **THEN** the summary reads "Hasta aquí por hoy", their profile has the run, the points of two islands and half of the 40, and the others play on

#### Scenario: A full bank between two evenings
- **GIVEN** a guest with room for one more point who leaves on the second island and spends all they have before coming back
- **WHEN** the party reaches the third island and the run ends
- **THEN** the run has paid three islands' points in all, the one it paid first among them

#### Scenario: Two windows on one computer
- **GIVEN** a host and a guest on the second island in two windows that share one profile
- **WHEN** the host gives the run up and then the guest's window counts what it lost
- **THEN** the log has that run once, "lo dejaste ahí", its islands are paid once, and no title offers to go on with it

#### Scenario: Leaving twice and staying to the end
- **GIVEN** that guest, who comes back, leaves again, and comes back once more
- **WHEN** the party reaches the third island and the run ends
- **THEN** their profile has one run, the points of three islands and each XP weighed once

#### Scenario: Left for another evening
- **GIVEN** a host and a guest on the second island
- **WHEN** the host picks "Guardar y salir", and another evening both go on with it and the run ends on the third
- **THEN** the guest saw the summary the first evening with the points of two islands and the host did not, and in the end each profile has one run and the points of three

#### Scenario: A call that takes too long
- **GIVEN** a guest on the second island whose host's phone rang
- **WHEN** they press "Salir" on that window
- **THEN** the run counts and the summary shows, as when they leave from the menu

#### Scenario: The host gives it up
- **GIVEN** a host and a guest on the second island, the guest with the question of the run menu open
- **WHEN** the host confirms "Abandonar"
- **THEN** each profile has one more run and the points of two islands, and the host's summary has no "Otra vez"

#### Scenario: Solo
- **GIVEN** exactly one player, offline, on the second island of a run
- **WHEN** they abandon it
- **THEN** the summary reads "Aquí lo dejaste" with the points of two islands, the log says "lo dejaste ahí", no Experiencia level moves, the run is not offered again and "Otra vez" starts another

#### Scenario: Solo, a run hardly begun
- **GIVEN** exactly one player, offline, alive on the first island
- **WHEN** they abandon the run
- **THEN** the title shows and nothing is counted

#### Scenario: Solo, no room on the disk
- **GIVEN** exactly one player, offline, who gives up a run on the second island with the disk full, so the summary says that it could not be saved
- **WHEN** they make room and leave the summary, home or with "Otra vez"
- **THEN** the run is in the profile, once

#### Scenario: Solo, left for later
- **GIVEN** exactly one player, offline, on the second island
- **WHEN** they pick "Guardar y salir", go on with the run and then give it up
- **THEN** nothing is counted the first time, and one run the second

### Requirement: A name for the raft
Once a player owns every rank of every boost, their Experiencia points SHALL buy, from `raft_wares.tres`, names for the raft and things to fly from its pole; a page once opened stays open whatever is given back, also before the first purchase. What is bought SHALL be kept for good, at most one name and one thing on at a time; pressing one that is on takes it off. None of it SHALL change anything but words and pictures. The run's raft SHALL carry the name its host had on when the run began, on every peer and in a run left for later; one gone on with keeps its own. A second raft built in the run SHALL be "II", a third "III" and so on. A raft with a name SHALL be told by it: when it is built, at its own prompts, when it breaks and floats again at sea, on the summary beside the mile and in the log, if the run built one. With no name every text SHALL stay as it was. A name SHALL have at most 18 characters, be handwritten, name no real person, boat or brand, and make no joke of a death. With exactly 1 player, offline, the same: they are the host of their own run.

#### Scenario: Solo, the first name
- **GIVEN** exactly one player offline with every boost bought and 5 points
- **WHEN** they buy a name of 3 points and start a run
- **THEN** 2 points are left, and at the finished raft the prompt reads "Zarpar en" and that name

#### Scenario: Solo, before the boosts
- **GIVEN** exactly one player offline with 12 points who lacks one rank of one boost
- **WHEN** they press a name on the page
- **THEN** nothing is bought, and the page says that the boosts come first

#### Scenario: The second raft
- **GIVEN** a run whose raft has a name and was lost at sea
- **WHEN** the party builds another
- **THEN** every player reads the name followed by "II"

#### Scenario: Two players
- **GIVEN** a host whose raft has a name and a guest whose own profile has another one on
- **WHEN** they play together
- **THEN** both read the host's name, in the lobby and in the run, and the guest's profile keeps theirs

#### Scenario: A run left for later
- **GIVEN** a run left for later on a raft with a name
- **WHEN** its host takes the name off and goes on with it
- **THEN** the raft still has the name it left with

### Requirement: Keepsakes that say they helped
A keepsake whose work nothing else on the screen shows (the Pluma de galleguito, the Nudo del pescador, the Pedazo de mapa) SHALL say one line of its own on the notice row, as news, the first time in a run it does that work, to the player who carries it and to nobody else. The feather does it when a gull would have gone for its holder's food, the knot when a rock or debris hits the raft and the raft is still whole, the map when it shows a way off, after that way's own hint. The words are the keepsake's data in Spanish and English, and a keepsake without them says nothing. Each of the three SHALL have three ways of saying it, and its holder reads the first they never read in any run, then the one read longest ago. The knot's SHALL say what the knot does, that it took part of the hit, and not that the raft held. A dead player's keepsake does no work and says nothing. A run left for later remembers which have spoken, on the island it was left on too. It works the same with exactly one player offline.

#### Scenario: Solo, a gull
- **GIVEN** exactly one player, offline, with the feather and a coconut, near a gull
- **WHEN** the gull looks for food twice
- **THEN** the coconut is still there and the feather's line showed once

#### Scenario: Solo, a rock
- **GIVEN** exactly one player, offline, on a raft with the knot
- **WHEN** a rock hits the raft and it holds
- **THEN** the knot's line shows; had the raft broken, nothing would

#### Scenario: Two players
- **GIVEN** a host and a client who carries the knot
- **WHEN** debris hits their raft
- **THEN** the client reads the line and the host does not

#### Scenario: Solo, the knot in the next run
- **GIVEN** exactly one player, offline, whose knot spoke in the last run
- **WHEN** it speaks in this one
- **THEN** it says it in other words

### Requirement: The ending's lines in even rows
A line of an ending's scene that is wider than the caption SHALL break in rows about as long as each other, in the middle of the caption, whose own width does not change.

#### Scenario: Solo, a line a little wider than the caption
- **GIVEN** exactly 1 player, offline, reading the scene of *Solo*
- **WHEN** a line comes that is one word wider than the caption
- **THEN** it stands in two rows about as long as each other, not in a full one over that word

### Requirement: What to press at the ending has a plate of its own
The line at the foot of an ending that says to press SHALL stand on a small dark plate as wide as it is, under the caption and the libreta and clear of both, so that it reads the same over sand, sea and night.

#### Scenario: Solo, landing on light sand
- **GIVEN** exactly 1 player, offline, reading the scene of a landing, whose picture is light sand at the foot
- **WHEN** the caption is up
- **THEN** the line that says to press stands on its plate, in the middle, and touches neither the caption nor the view's edge

### Requirement: Taken home from the last crossing
On the summary of a run that a cutter ended (`devuelto`), the row of this peer's living player SHALL say how that could have been met with, as a death's row does ("What to do next time"): after "Pa' que no te pase otra vez: ", or, when their run before this one ended the same way, after "Otra vez la misma piedra. A ver si con esto: " for a tip they have not read in an earlier run and "Otra vez la misma piedra. Te lo dije una vez y te lo digo otra: " for one they have; the first tip of the state `devuelto` of `death_tips.tres` they have not read, and once all were read the one read longest ago. The row still has no line about arriving. No other row says it.

#### Scenario: Solo, taken home three times
- **GIVEN** a 1-player offline profile and two tips for being taken home
- **WHEN** three runs in a row end that way
- **THEN** the first says to tie down, the second to paddle out of the light at once, and the third to tie down again
- **AND** the second opens with "Otra vez la misma piedra. A ver si con esto: ", and the third with "Otra vez la misma piedra. Te lo dije una vez y te lo digo otra: "

#### Scenario: Solo, arrived
- **GIVEN** a 1-player offline run
- **WHEN** its player lands
- **THEN** their row has no tip

### Requirement: The summary claims only what the run knows
A one-liner, a nickname's reason or a tip on the run summary SHALL claim nothing about the run that the game did not record: not who else worked, not what the player ate, not whether they were alone. It SHALL not decide the player's gender, in either language. A tip that names a thing SHALL call it what the game's own screens call it, and what it advises SHALL work as said.

#### Scenario: The driftwood tip
- **GIVEN** a 1-player offline run whose player drowned
- **WHEN** the tip about the wreck shows
- **THEN** it says to carry two loose pieces of driftwood, because wood tied up in a bundle does not count for mending the raft

#### Scenario: The one who pointed
- **GIVEN** a run in which a player pointed sixteen times and also carried the barrels
- **WHEN** their nickname shows
- **THEN** its reason gives the sixteen times and says nothing of who carried

### Requirement: A nickname counts what its words say
Each thing a nickname asks for SHALL be counted where it happens in the run, and only when it is what the words say: a rope pulled tight at sea counts for each player pulling it; standing somebody up counts only for somebody else; a catch taken from a trap counts as fishing only when it came out of the water.

#### Scenario: Solo, up from a last stand
- **GIVEN** one offline player in their last stand
- **WHEN** they drink and stand up
- **THEN** nothing is counted for having got people off the ground

#### Scenario: Solo, ropes
- **GIVEN** one offline player who pulls six ropes tight over the run
- **WHEN** the summary gives nicknames
- **THEN** the one for the ropes can be theirs

### Requirement: The words between two runs hold
What the summary and the lobby say of the next run SHALL be so. When a run leaves the Experiencia level where it was (a run given up or cut short, a landing that stays with the family, the last level), the line on it SHALL say that the next one comes just as easy, and never easier; beside how a run moves the level, the Recuerdos page SHALL say that one left halfway does not. A guest whose run waits for its host SHALL read that they start on the shore, on the host-lost screen and on the summary, and that what was done or found on that island does not come back, on the first at least. One whose player had died SHALL read in place of both that they go in only to watch, under the heading of a run that goes on and not "Fin del viaje", and, if they have not come back yet in that run and there is another island ahead ("A dead friend comes back once"), that they come back on the next one. On its way home from such a summary, for a player who was alive or comes back on the next island, the title SHALL have the focus on "Unirse", with whose run waits beside it. One missing friend is named in the singular.

#### Scenario: Solo, a run given up at level 1
- **GIVEN** exactly 1 player, offline, whose level is 1
- **WHEN** they give up a run on the second island
- **THEN** the summary says "Ayuda del mar: 1." and "La próxima viene igual de suave", with its numbers

#### Scenario: Solo, the first loss
- **GIVEN** exactly 1 player, offline, whose level is 0
- **WHEN** they die
- **THEN** the summary says "La próxima viene más suave"

#### Scenario: The friend's evening ends
- **GIVEN** a host and a guest alive on the second island
- **WHEN** the host picks "Guardar y salir" and the guest goes home
- **THEN** the guest reads both times that they start on the shore, and the title has "Unirse" under their hand and beside it whose run it is and on which island

#### Scenario: A friend who had died
- **GIVEN** a host alive and a guest whose player died on the second island and has not come back yet in this run
- **WHEN** the host picks "Guardar y salir" and the guest goes home
- **THEN** the window and the summary say that they go in to watch and come back to life on the next island, neither says that they start on the shore, and the summary is headed "Hasta aquí por hoy"

### Requirement: What is told between runs does not wear out
The sentence after the count of cays seen SHALL change with the count: from the second third of the way on, no two of three counts in a row have the same. Coconuts, which every run has, SHALL have more than one nickname within reach of a short run. In English, the line that offers a name for the raft SHALL say what the name means.

#### Scenario: Solo, one new cay a run
- **GIVEN** exactly 1 player, offline, who has seen 12 of 18 cays
- **WHEN** their next three runs each show them one more
- **THEN** the three summaries say three different things after the count

#### Scenario: Solo, coconuts twice
- **GIVEN** exactly 1 player, offline, called "Susto del Coco" last run for six coconuts
- **WHEN** this run brought down ten and nothing else stands out
- **THEN** they have another nickname

### Requirement: The ending's picture lives
While the scene of an ending is read, its picture SHALL move as the game does: each person in it breathes, one whole pixel up for 0.9 s and down for 0.9 s, each 0.37 s after the one before, so no two neighbours rise or fall at the same moment; a palm's crown leans a pixel; where a coast has lamps they burn steady, as the true shore's do at sea; by day a gull crosses with its shadow under it, the first 1.6 s after the picture comes up and then one every 10 s, each the other way; and a place that is all water rides a swell of 1 px. What moves SHALL be found in the picture that was drawn (its people, its palms, its ground, its hour), so a new drawing of it lives the same. A picture kept in the Recuerdos page SHALL be still: it is a photo. Drawing only, on each peer from its own clock; solo it is the same.

#### Scenario: Solo, a lone balsero at the phone
- **GIVEN** one offline player whose final crossing ends with them alive
- **WHEN** the scene is read over the *Solo* picture
- **THEN** their figure breathes, the palms lean, and a gull crosses over them

#### Scenario: Four who made it
- **GIVEN** a landing in *Todos* with four figures
- **WHEN** 9 s pass
- **THEN** each was a pixel taller for half of them, and no two side by side moved at the same moment

#### Scenario: The coast's lamps
- **GIVEN** one offline player at an ending whose picture has a coast with lamps
- **WHEN** it is watched
- **THEN** every lamp stays lit: on the last crossing it is the false ones that flicker

#### Scenario: The album's photo
- **GIVEN** a solo player who opens an ending in the Recuerdos page
- **WHEN** they look at its picture
- **THEN** nobody in it moves

### Requirement: The captions arrive one after another
A new line on the ending's caption, or on the libreta's leaves after it, SHALL come in from 4 px under its place, faint in its first two steps, while the caption's paper grows to its new height and the lines before it walk to theirs, all within 0.15 s. When the scene is read the caption SHALL leave downwards as the libreta slides in, and the shade SHALL come down over the picture in 8 even steps. Every line has its final place, its full text and its whole reading time from the frame it is written. Solo and co-op are the same.

#### Scenario: Solo, the third line of a scene
- **GIVEN** a solo landing's scene with two lines on the caption
- **WHEN** the third is written
- **THEN** the first goes, the second walks up to its place, the third rises 4 px into its own, and 0.15 s later nothing moves

#### Scenario: Timings are those they were
- **GIVEN** the same pages read on the card before and after this change
- **WHEN** each has had its reading time
- **THEN** each page turned at the same moment

### Requirement: The medal that was spent
On the run summary, the reader's own row SHALL say, for a player who died after the Medalla de la Caridad had got them up in that run, that it already had: "La Caridad ya te había levantado una vez en este viaje. Los milagros también van por la libreta: uno por cabeza.", between the joke and the tip. Nobody reads it of anybody else, nor on a run the medal did nothing in, nor when they lived; a guest whose body was made anew after the medal was spent (they dropped out and came back, or the run was opened again another day) may read nothing of it. The same with exactly 1 player, offline.

#### Scenario: Solo, up once and down again
- **GIVEN** exactly one player offline with the medal in the bag, whom it got up on island 2
- **WHEN** they die on island 4 and the summary shows
- **THEN** their row says the medal had already got them up once, over the tip

#### Scenario: Solo, no medal
- **GIVEN** exactly one player offline who died with no medal in the bag
- **WHEN** the summary shows
- **THEN** no row speaks of it

#### Scenario: A friend's medal
- **GIVEN** a party of two in which Papo died after his medal had got him up
- **WHEN** Yuni's summary shows
- **THEN** Papo's row says nothing of the medal

### Requirement: What a landing says of the sea's help
A landing that lowers the Experiencia level SHALL say so, on the summary of a player who lived to see it, in a sentence that goes by how many times they have lived to see land (at least seven, data, in Spanish and in English), and not by the level, which comes back to the same number time and again. Every one SHALL be true at any level and for a guest, so none promises what the next run brings. No percentage follows it. A player who had died before the landing reads that their people arrived ("Experiencia levels (world easing)"). The same with exactly 1 player, offline.

#### Scenario: Solo, the first landing
- **GIVEN** exactly one player offline at level 5 who has never landed
- **WHEN** they land
- **THEN** the summary reads "Ayuda del mar: 3 (antes 5). Llegaste, y el mar se picó: eso es respeto."

#### Scenario: Solo, a loss and a landing, over and over
- **GIVEN** exactly one player offline at level 0
- **WHEN** they lose a run and land the next, five times
- **THEN** the five landings lower the level from 1 to 0 in five different sentences

#### Scenario: Solo, nothing left to lower
- **GIVEN** exactly one player offline at level 0 who lands
- **WHEN** the summary shows
- **THEN** it says nothing of a level that fell

#### Scenario: A guest
- **GIVEN** a guest at level 4 who lands on a friend's boat
- **WHEN** their summary shows
- **THEN** it says that their level went down to 2 and says nothing of what the next run brings

### Requirement: The other face of a cay
A cay with several faces is called by one name at the forks and by the arrow. When a run first stands on its plain face and the player's profile already counts another of its faces, the summary SHALL name it "<name> (el otro)" ("<name> (the other one)"), so that it does not call new a place that the game itself named to them before. A face with a name of its own keeps it. The same with exactly 1 player, offline.

#### Scenario: Solo, the storm key after the hotel
- **GIVEN** exactly one player offline who slept in the half-built hotel in an earlier run, on what the arrow called the storm key
- **WHEN** a run in which they first stood on the plain storm key ends
- **THEN** the prize names "el cayo de la tormenta (el otro)"

#### Scenario: Solo, the first of them
- **GIVEN** exactly one player offline who has seen no face of the storm key
- **WHEN** a run in which they stood on the plain one ends
- **THEN** the prize names "el cayo de la tormenta"

### Requirement: What a run leaves is not called all of it
The summary SHALL name the skill levels that the next run starts with as part of what was learned, never as all of it, since they stop short of the last level a run can reach. When the run raised one of them it SHALL name every level that the next run starts with, those raised by earlier runs too, so that no skill seems to be lost; when it raised none it says nothing of them.

#### Scenario: Solo, a run that reached the last level
- **GIVEN** exactly one player offline who read "Ya eres un bárbaro: Pesca 3" in the run
- **WHEN** the run ends and Pesca 2 stays for the next one
- **THEN** the summary says "De lo aprendido, te llevas: Pesca 2."

#### Scenario: Solo, one raised and one from before
- **GIVEN** exactly one player offline who began the run with Medicina 1 and gained Pesca 2 in it
- **WHEN** the summary shows
- **THEN** it names Pesca and Medicina as what the next run starts with

### Requirement: Level 0 after a landing, in other words
At level 0 the Recuerdos page SHALL say the level's line to whoever has landed in one of at least three ways, a landing after another, the first one first; none SHALL take them for a stranger. The summary leaves out a level that was 0 and is 0 ("Experiencia levels (world easing)"). Solo the same.

#### Scenario: Solo, two landings running
- **GIVEN** exactly one player, offline, at level 0, whose run lands, and then the next one too
- **WHEN** they open the Recuerdos page after each
- **THEN** the first time it reads "Ayuda del mar: 0 de 8. El mar ya sabe quién tú eres: por eso no te regala na'.", and the second time it says it in other words

### Requirement: A lone landing is told as one
The narrator of *Solo* SHALL speak to the one player who landed ("Pisas arena"), its epilogue lines included, and SHALL NOT say "we", in either language. The other landings keep "we" for those who are there.

#### Scenario: Solo landing
- **GIVEN** a 1-player run that lands with no companion
- **WHEN** *Solo* plays
- **THEN** its piling line begins "Pisas arena" in each of its three ways ("Pisas arena. Ahora faltan los papeles, que nadan más despacio que tú.")

#### Scenario: Landing with a companion
- **GIVEN** a 1-player run that lands with El Chino
- **WHEN** *Todos* plays
- **THEN** its piling line begins "Pisamos arena" in each of its three ways ("Pisamos arena. Ahora faltan los papeles, que nadan más despacio que nosotros.")

### Requirement: Whoever is missing, one or several
The lines of an ending about a player or a companion who did not arrive SHALL hold for one and for several. A line of the summary about how somebody died, which every player reads under that player's name, SHALL NOT call them "you". Over the summary of a run in which the guard caught everybody still alive, a player who had died before SHALL read the heading of a run that is over, not that they were sent back. With exactly 1 player, offline, who lost one companion, the lines hold as well.

#### Scenario: Two friends, one arrives
- **GIVEN** a party of two of whom one died on the way
- **WHEN** the other lands and the ending plays
- **THEN** its lines speak of whoever is missing, and not of several

#### Scenario: Dead before the capture
- **GIVEN** a party of two on the last crossing, one of them dead
- **WHEN** the cutter takes the other and the run ends
- **THEN** the dead one's summary is headed "Fin del viaje" and the other's "Devuelto"

#### Scenario: Solo, a companion lost
- **GIVEN** exactly 1 player, offline, who lands without the one companion they had
- **WHEN** the ending plays
- **THEN** the line about whoever is missing holds

### Requirement: A level gives nobody what their trade gave them
The notice of a gained level SHALL NOT give as its prize something the player could do already by their trade. For a Maestro, who holds the course through the Gulf Stream from the first day, the level of Navegación that gives it to everybody else says what that level also gives.

#### Scenario: Solo, a Maestro's Navegación
- **GIVEN** exactly one player, offline, a Maestro
- **WHEN** they reach the level of Navegación from which anybody holds the course
- **THEN** the notice says that falling in the water tires them less, and nothing of the Gulf Stream

#### Scenario: Solo, a Pescador's Navegación
- **GIVEN** exactly one player, offline, a Pescador
- **WHEN** they reach that level
- **THEN** the notice says that the Gulf Stream no longer pushes them off course

### Requirement: Who is who
"Lo visto" SHALL list everybody whom "NPC memory" remembers a player by and who may wait on some cay of the journey, in the order a run may bring them, and after them whoever waits on none, only once met.
- **Met in some earlier run:** the name, who they are (`NpcData.description_es/en`), and in how many runs they and this player have met. If they have landed in any of this player's runs, it SHALL say in how many, as something of theirs: the count is the party's, so it goes up for a player who died before the shore and for one who never talked to them.
- **Not met:** never the name. It SHALL say on which cay there may be somebody who is missing from the list and around which mile: the first of that person's cays that the player has seen, or, with none seen, the mile of the first of all. After that comes the clue that person's file gives (`unmet_hint_es/en`): what to look or listen for.

The cays SHALL be worked out from the same spawn rules that stand people on an island, a variant that leaves somebody out included, so somebody new is on the list with no script change. Who they are SHALL hold for whoever met them once, on any of their cays and in any run, and SHALL NOT tell what they keep for whoever earns it. Everybody who waits on a cay SHALL have a clue in both languages, true at any hour and on each of their cays. Nobody is met on the page: it reads the profile and changes nothing. The profile counts a run once it is over, so of what is missing the page SHALL say that it is missing from the list, never that the player does not know it or has not seen it: in a run put away for another day they may have. The same with exactly 1 player, offline; in co-op each player reads their own.

#### Scenario: Solo, somebody met
- **GIVEN** exactly one player offline who met El Loco in two runs
- **WHEN** they read his row
- **THEN** it says who he is, and "Se han visto en 2 travesías."

#### Scenario: Solo, somebody who landed too
- **GIVEN** exactly one player offline who met Papo once and landed with him
- **WHEN** they read his row
- **THEN** it ends "Se han visto en una travesía. Ya llegó a la Florida una vez."

#### Scenario: Solo, somebody not met on a cay the player knows
- **GIVEN** exactly one player offline who has been on the rocky cay and on no reef, and never met Yusnavy
- **WHEN** they read his row, "¿?"
- **THEN** it says "En el cayo de piedra, por la milla 20, puede haber alguien que falta en esta lista. Si oyes cantar un strike y no hay estadio, agacha la cabeza: lo que viene es una piedra."

#### Scenario: Solo, somebody on a cay not seen
- **GIVEN** the same player, who never saw the storm cay
- **WHEN** they read Rosita's row
- **THEN** it says "En un cayo que falta en esta lista, por la milla 52, puede haber alguien que falta también.", and her clue

#### Scenario: The captain
- **GIVEN** a player who was never questioned by Captain Rodríguez
- **WHEN** the page opens
- **THEN** no row and no total speaks of him; once he has questioned them, he is the last row

#### Scenario: Solo, a run put away
- **GIVEN** exactly one player offline who met Ramón on the coast cay in their first run and left the run for another day
- **WHEN** they read his row from the title
- **THEN** it is still "¿?", and what it says holds: somebody is missing from this list, on a cay that is missing too

#### Scenario: Nobody is looked for where they never stand
- **GIVEN** a player who has seen the rocky cay and not the coast cay, and never met Yunior
- **WHEN** they read his row
- **THEN** it does not name the rocky cay, where he has no ground to stand on
