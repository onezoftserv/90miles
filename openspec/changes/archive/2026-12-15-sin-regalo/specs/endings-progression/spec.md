## MODIFIED Requirements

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
