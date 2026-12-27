## MODIFIED Requirements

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
