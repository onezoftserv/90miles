## MODIFIED Requirements

### Requirement: Experiencia levels (world easing)
Each lost run (every player dead, or returned) SHALL add one Experiencia level (max 8), persisted in the install's profile (`user://perfil.cfg`, section `experiencia`). Per level the world SHALL apply: thirst and hunger drain ×0.97 (compounding, min ×0.76), patrol period +10 s, downed timer and solo last stand +5 s, and on every island of the journey a quarter more of the island's own driftwood and coconuts. The share is of what the island lays of each for this party at its stage: its pick-ups by their own count, its palms by theirs, rounded to the nearest unit. An island that lays none of an item gets none of it, so the late islands stay thinner than the early ones at every level (sin-regalo; it was one driftwood and one coconut per island, flat). Per level the party's shared raft SHALL also lose 5% less of its integrity to every hit (a rock, a waterspout, a squall, a shark, debris; not a leak, and not a board) and 10% less of its lashing wear to every landing, and the run's last island, where it is a bar or a buoy with no palms, SHALL hold a quarter of a rope for each player beside its driftwood, rounded: none at level 1, one at levels 2 to 5, two from level 6 (la-mano-del-mar). At level 0 none of this applies. A landing SHALL subtract 2 levels (min 0). Abandoning a run from the menu moves no level (what it pays: "A run that goes on without its player"). In co-op the host's level applies to the world and to every player's downed timer, because a client's profile is its own file and the host never trusts a client-reported value; the host sends the level to joiners in the world state. The secret cay is not an island for the per-island driftwood and coconuts: its contents never grow with levels, solo or co-op. Every page SHALL call the level by what it is, the sea's help ("Ayuda del mar"), and never "Experiencia" or a level of the player's. The summary SHALL show the new level and the old one, but for a level that was 0 and is 0, as when a player at level 0 lands, which it leaves out (ui-shell, "News on the summary's buttons"). A level gained, or kept above 0, adds the level's line and what it eases next run (thirst and hunger, coconuts and driftwood, the hits to the raft, in the tuning's numbers); a client reads instead that on someone else's boat the owner's help applies. A level lost to a landing says that the party landed and that the sea took it as a challenge, in the words of a player who made it or of one who had died before. At level 0 a player who has landed SHALL not be called a stranger on the Recuerdos page, nor be told that the sea has not eased anything yet. The Recuerdos page SHALL show, under the level and its line, what the level eases in the tuning's numbers (the drains, the islands' share, the patrol's and the downed seconds, what the raft's hits and landings lose) and how a run moves it (a loss adds one level, a landing takes two). Every number is data (`experiencia_tuning.tres`). (Changes docs/GAME_DESIGN.md §14 "Difficulty and carry-over".)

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
- THEN under "Ayuda del mar: 3 de 8." and its line it reads "Sed y hambre −9%, coco y madera +75% por isla", the patrol's 30 s and the downed 15 s, "La balsa pierde 15% menos con cada golpe y 30% menos al llegar.", and "Si pierdes, la ayuda sube un nivel; si llegas, baja dos niveles; si lo dejas a medias, igual.", and last "En partida ajena cuenta la ayuda de quien hospeda." (`cada-oficio-cumple`)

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
- **THEN** the summary reads "Ayuda del mar: 3 (antes 2). Ya sabes dónde 'tá el agua. La próxima viene más suave: sed y hambre −9%, coco y madera +75% por isla, golpes a la balsa −15%."

#### Scenario: Solo, a champion
- **GIVEN** exactly one player offline at level 0 whose run lands
- **WHEN** they open the Recuerdos page
- **THEN** it reads "Ayuda del mar: 0 de 8. El mar ya sabe quién tú eres: por eso no te regala na'." and, under it, only how a run moves it and whose help counts in somebody else's run

#### Scenario: A friend dead before the landing
- **GIVEN** a party of two at level 5 whose first player died on island 5 and whose second lands
- **WHEN** the first player's summary and log are read
- **THEN** the summary reads "Ayuda del mar: 3 (antes 5). Tu gente llegó, y el mar se picó: eso es respeto." and the log "Tu gente llegó", with the day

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

### Requirement: What the run won
The run summary SHALL show, under the reader's own row and the heading "Lo que ganaste", one prize for each thing the run won for this install: its picture (a star when it has none), its name and what it is good for or where it is picked. In order: an ending read for the first time, an oficio, keepsakes, hairs and hats, the plants and the recipes kept for good, the ways off crossed by for the first time (the raft is never one) and the journey's cays reached for the first time, each variant apart (never on an install's first run), both with how many of how many the player has now, and the people met for the first time. The prizes SHALL come out one after another with a sound, or all at once with "Reducir destellos". A run that won nothing SHALL show no heading. Under it, "Para el próximo viaje" SHALL hold the points, the skills whose carried level this run raised, and the level, but for one that was 0 and is 0 (ui-shell, "News on the summary's buttons"); the closest thing to win has a plate of its own ("The closest thing to win"). After the Recuerdos page closes, the points SHALL be the ones left, and a keepsake just won SHALL say whether it still comes along. The album's total SHALL say how many kinds were seen first in this run. In co-op each player reads their own. The secret cay is never named. The same with exactly 1 player, offline.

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

### Requirement: Whose level counts
Under what a level eases and how a run moves it, the Recuerdos page SHALL say that in somebody else's run the host's help counts. It fits the page at every level, in both languages. A lone player reads the same page.

#### Scenario: Solo, reading the page
- **GIVEN** exactly one player offline at level 0, 3 or 8
- **WHEN** the Recuerdos page opens
- **THEN** the level's lines end with "En la partida de otro cuenta la ayuda del anfitrión.", and the whole page is inside the view
