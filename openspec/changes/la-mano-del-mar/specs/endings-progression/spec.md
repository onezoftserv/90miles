## MODIFIED Requirements

### Requirement: Experiencia levels (world easing)
Each lost run (every player dead, or returned) SHALL add one Experiencia level (max 8), persisted in the install's profile (`user://perfil.cfg`, section `experiencia`). Per level the world SHALL apply: thirst and hunger drain ×0.97 (compounding, min ×0.76), patrol period +10 s, downed timer and solo last stand +5 s, and on every island of the journey a quarter more of the island's own driftwood and coconuts. The share is of what the island lays of each for this party at its stage: its pick-ups by their own count, its palms by theirs, rounded to the nearest unit. An island that lays none of an item gets none of it, so the late islands stay thinner than the early ones at every level (sin-regalo; it was one driftwood and one coconut per island, flat). Per level the party's shared raft SHALL also lose 5% less of its integrity to every hit (a rock, a waterspout, a squall, a shark, debris; not a leak, and not a board) and 10% less of its lashing wear to every landing, and the run's last island, where it is a bar or a buoy with no palms, SHALL hold a quarter of a rope for each player beside its driftwood, rounded: none at level 1, one at levels 2 to 5, two from level 6 (la-mano-del-mar). At level 0 none of this applies. A landing SHALL subtract 2 levels (min 0). Abandoning a run from the menu changes nothing. In co-op the host's level applies to the world and to every player's downed timer, because a client's profile is its own file and the host never trusts a client-reported value; the host sends the level to joiners in the world state. The secret cay is not an island for the per-island driftwood and coconuts: its contents never grow with levels, solo or co-op. The summary SHALL show the new level, the old one and the level's line. The Recuerdos page SHALL show, under the level and its line, what the level eases in the tuning's numbers (the drains, the islands' share, the patrol's and the downed seconds, what the raft's hits and landings lose) and how a run moves it (a loss adds one level, a landing takes two). Every number is data (`experiencia_tuning.tres`). (Changes docs/GAME_DESIGN.md §14 "Difficulty and carry-over".)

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
- THEN under "Experiencia 3 de 8" and its line it reads "Sed y hambre −9%, coco y madera +75% por isla", the patrol's 30 s and the downed 15 s, "La balsa pierde 15% menos con cada golpe y 30% menos al llegar.", and "Perder sube un nivel; llegar baja dos niveles."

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
- THEN the profile is at level 3 and the summary says "Nivel 3 (era 5)"

#### Scenario: No bonus on the cay
- GIVEN a 1-player run at Experiencia level 8
- WHEN the party lands on the secret cay
- THEN it holds its listed coconuts and driftwood, with no extra driftwood or coconut

#### Scenario: Solo
- GIVEN exactly one player offline whose profile is at level 3
- WHEN the run starts
- THEN the run plays at level 3, and a lost run leaves the profile at level 4

### Requirement: The between-runs layer is held to a measured band
The run bot's table SHALL measure difficulty with a careful player who knows only what it has seen (`--policies=attentive --sight=11`), over run seeds 1 to 20, solo and with four players. With nothing carried between runs that player SHALL win 35% to 55% of runs; at Experiencia level 0 with every keepsake opened (the Medalla and the Nudo chosen), every skill carried to its cap and every boost at its top rank (`--meta=0`) it SHALL win at most 65%. The novice SHALL win at most 15% with nothing carried. The novice who carries everything at the top Experiencia level, alone (`--policies=novice --party=1 --meta`), SHALL win 35% to 55% (owner, 2026-12-22): the levels exist for that player. A change to the reefs, the sea, the norte or the last island is measured on that row too. A result within noise of a band's edge is judged over more seeds, not retuned. The permanent layer is held to that band by these numbers: carried skill XP never lifts a skill past level 2 (`experiencia_tuning.tres` `carry_cap_level`), the Nudo del pescador cuts rock and debris damage to the raft by 15%, and Pomo de agua, Soga and Cuero curtido have one rank each (Aguante two, Chispa one). The levels between are not held to a win rate: a level is gained per lost run and two are lost per landing, so a player settles where they land about one run in three. With exactly 1 player the same holds.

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
