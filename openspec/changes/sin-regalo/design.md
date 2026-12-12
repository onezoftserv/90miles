# Design: sin-regalo

## The finding

`docs/GAME_DESIGN.md` §14 says a level of Experiencia adds "one extra driftwood and one extra coconut per island", and that at the cap that is "enough to feel the game meet you halfway, not enough to remove the pressure". The second sentence stopped being true when the reefs were thinned on purpose for thirst.

What the islands lay at level 0 and at the top level, before and after this change (seed 1, main 880933c with `la-sequia` (#203) and the review fixes):

| Island | Coconuts, lone player: level 0 / level 8 before / after | Party of four: level 0 / 8 before / after |
| --- | --- | --- |
| 1 sandbar | 7 / 15 / 21 | 28 / 36 / 84 |
| 2 coast cay | 10 / 18 / 30 | 40 / 48 / 120 |
| 3 reef | 4 / 12 / 12 | 16 / 24 / 48 |
| 4 reef | 3 / 11 / 9 | 12 / 20 / 36 |
| 5 reef | 2 / 10 / 6 | 8 / 16 / 24 |
| 6 reef | 1 / 9 / 3 | 4 / 12 / 12 |

Driftwood: a lone player 8 on every island, 16 at level 8 before and 24 after; a party of four 14, then 22 before and 42 after.

Before, a lone player's island 6 held nine times its level-0 grove at the top level, and a party of four's sandbar under a third more. After, every island holds three times its own, so the ramp keeps its shape at every level and a party grows by its own stock. Over the six islands a lone player at level 8 finds 81 coconuts instead of 75: more on the early islands, and on islands 5 and 6 together 9 instead of 19. A party of four finds 324 instead of 156, per head what one player finds.

## Decisions

- **D1. A share of the island's own stock, not a flat unit.**
  - Each level adds `island_share_per_level` (a quarter) of what the island lays of each item for this party at its ramp stage, rounded to the nearest unit.
  - The stock comes from the same maths that lays the island (`SandbarIsland.party_pickups` and `party_coconuts`, without extras). So the share follows every rule that sets the stock: party size, the stage thinning and the raft's per-player wood.
  - The pick-ups and the palms each grow by their own count. Before, a coconut extra went to the palms only.
  - An item with no share, or one the island lays none of, gets none, as before.
- **D2. Three times the island's own at the cap: a quarter.** Measured at level 8 twice (tables below).
  - First, on main before `la-sequia`: a sixteenth took the novice from 11 to 7 wins of 20, an eighth to 9. The change was first built with an eighth.
  - `la-sequia` (#203) then thinned the reefs from the first one. Measured again on main with it and the other review fixes: the flat rule gives the novice 13 of 20, an eighth 4 (thirst took 10 of the 16 losses), a quarter 11.
  - la-medida's D3 left the levels alone because the +1 and −2 steps settle a player near one landing in three, provided level 8 is enough for the weakest player. 4 of 20 is not: a novice would sit at the cap and lose four runs in five. A quarter clears it with room, two wins under the flat rule, so the steps settle the novice below the cap.
  - The late flood stays cut: a lone player's island 6 holds 3 coconuts at level 8, not 9. The early islands and the driftwood give more than the flat rule did. Driftwood is not what the thirst tuning thins, and about half the novice's losses at level 8 are at sea.
  - A party of four now gets per head what a lone player gets. That is the rubber band working: a party that lands more than a third of its runs at level 8 loses two levels per landing, until it settles lower.
- **D3. Rounded to the nearest unit, per island.** A grove of one gains nothing at the first level (1 coconut × 1/4 rounds to 0), one at level 2 and two at level 8. Rounding up would give every grove a coconut from level 1: the flat rule again, for the thinnest islands.
- **D4. The page states the rule.**
  - The Recuerdos page writes, under the level and its line, what the level eases in the tuning's own numbers and how a run moves the level.
  - The level's lines ("El mar te trata de tú") stay. They are the sea's voice, and the numbers under them now say what it means.
  - The summary already says "llegaste, el mar se pone duro otra vez" when a landing takes levels away. It is unchanged.
- **D5. The name stays.** The review suggested a rename (for example "Ayuda del mar"). §14 is the owner's design and names the whole carry-over "Experiencia". The page now says plainly what the level does, which answers the review without renaming the owner's mechanic.

## Measured

Setup:

- `tests/manual/run_bot_table.tscn --meta=8 --events`, solo, with everything carried (keepsakes, skill carry, boosts).
- The same seeds for each column. First on main f5b4bc3 with the review fixes queued before this change: the sixteenth with the data at 0.0625, the eighth with `--set=res://resources/experiencia_tuning.tres:island_share_per_level/coco=0.125` (and `driftwood`).
- Then on main 880933c (with `la-sequia`) and every other review fix: the flat rule on the commit before this change, the eighth and the quarter with this change, each passed with `--set` as above. The quarter is now the shipped data.
- Logs are in the project files under `harsh-review-2026-12-12/sin-regalo-bot/` (the first measure) and its `after-la-sequia/` folder.

| Level 8, solo, before `la-sequia` | Flat +1 a level (before) | A sixteenth a level | An eighth a level |
| --- | --- | --- | --- |
| Novice, seeds 1-20: wins | 11 | 7 | 9 |
| Novice: how the losses ended | drowning 7, reef shark 2 | drowning 8, thirst 4, reef shark 1 | drowning 6, thirst 4, reef shark 1 |
| Careful explorer (`--sight=11`), seeds 1-10: wins | 9 (one death of hunger) | 10 | 10 |

| Level 8, solo, with `la-sequia` | Flat +1 a level (before) | An eighth a level | A quarter a level (shipped) |
| --- | --- | --- | --- |
| Novice, seeds 1-20: wins | 13 | 4 | 11 |
| Novice: how the losses ended | drowning 6, thirst 1 | thirst 10, drowning 4, hunger 1, raid crab 1 | thirst 5, drowning 4 |
| Careful explorer (`--sight=11`), seeds 1-10: wins | not measured | 10 | 9 (one death of thirst) |

Before `la-sequia` the novice at level 8 died at sea first under every rule. With the thinner reefs, an eighth turned its losses to thirst on the late reefs; a quarter halves them, and costs the novice two wins of the flat rule's thirteen.

Level 0 is untouched by construction: no share applies there, so every table measured at level 0 holds, `test_run_bot.gd` included.

## Reference games

- **Shattered Pixel Dungeon** `Challenges.java` (`NO_FOOD`) and `Food.satisfy`.
  - The "On diet" challenge divides what every food gives by three. It is a proportional rule on the existing food curve, not a flat change, so the dungeon's own scarcity keeps its shape. Its description states the effect in plain numbers.
  - Borrowed: scale the island's own stock by a share, and say the effect in numbers on the page where the player sees it.
  - Rejected: making it a choice. §14 makes Experiencia automatic.
- **DCSS** `crawl-ref/source/newgame.cc`: every game starts from species and background alone, with no world easing.
  - Rejected as a whole: the owner wants Experiencia.
  - It confirms that level 0, where every other tuning is measured, must stay untouched. This change touches nothing at level 0.
- **Brogue CE** `src/brogue/RogueMain.c` (`initializeRogue`): seeded runs, no meta. Borrowed: the same seeds before and after, so the rules are compared run for run.
- **Don't Starve Together** (wiki page "World Settings"): resource abundance is set openly per kind, in named steps that scale every source of that kind together. It does not add a fixed number of items to each area.
  - Borrowed: easing as a proportional, visible setting.
  - Rejected: presets the player picks.

## What is left

- `la-sequia` (#203) merged before this change shipped. The share applies on top of whatever an island lays, but an eighth of the thinner reefs was too little for the novice, so it is a quarter (D2).
- A party of four at level 8 was not measured with the bot; the share gives it per head what one player gets.
