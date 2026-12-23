> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 6). It needs `quien-es-el-ultimo` (the number that is chosen), `que-viaje-es` (which runs bring things from home) and `el-amarillo` with `a-mano-alzada` (the post's last words). Written on 2026-12-23 against main at `82bae3e0`; check the file names again before starting.

## Why

When a run ends, what goes on to the next one is numbers: a level, points, practice. Nothing in it is something you *did*. The run that ended and the one that starts do not touch.

*Lo guardao* is what everybody in Cuba has put away for when things get worse. This lets you do it: halfway across you leave one thing in an old tin, go on without it, and find it in your next run. If nobody has been there first. (The piece is *lo guardao*; the change is `la-lata`, because `lo-guardado` and `guardado-entero` are already the names of others.)

## What Changes

- **A tin under a sign** on islands 3 and 4, from your sixth trip on, near the raft. The sign says that there is nothing buried there. Somebody has written under it that there is.
- **One press leaves the thing in your hand** for your next trip. One press takes it back, as long as you are still on that island; after that it is for the next trip. One thing, small, that you cannot drink and that does not rot.
- **In your next trip the arrow says where it is**: a tin hangs from the board when it points to that kind of island, and the narrator tells you once, with what you left. The number of the run is chosen so that one of the forks always offers it. Going there is up to you, and it waits for as long as it takes. Until you open it there is no other tin.
- **One time in three somebody got there first.** They do not steal: they swap, and explain themselves in writing. Twelve swaps with their notes, and one for everything else.
- **The last page of a run says it**: under "Para el próximo viaje", what waits for you and where; and the libreta thanks you for it.
- **Solo**, it is a present from you to yourself. **With friends**, there is one tin, the host's. Anybody can put something in it for the host's next trip; only the host takes it out.
- The daily and a clave have no tin, and the one you left waits.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `core-services`: MODIFIED "Going on undoes nothing" (as `el-rumbo-puesto` leaves it).
- `endings-progression`: ADDED "The tin"; MODIFIED "The host's next number", "What a run takes in", "What a run gives back", "The between-runs layer is held to a measured band".
- `journey`: ADDED "The road to the tin"; MODIFIED "The arrow post".
- `coop-networking`: ADDED "One tin a party".
- `libreta`: ADDED "The tin in the libreta".

## Impact

- New: `scripts/run/lata.gd` (what fits, the swap, the road, pure), `scripts/run/lata_tuning.gd` with `resources/lata_tuning.tres`, `scripts/run/lata_keeper.gd` (a child of the travel), `scenes/structures/lata_spot.gd`, its drawings, which are done (`docs/v2/art/la-lata.md`): the tin (`assets/art/structures/lata.png`: open, closed, hung) and its sign (`sign_lata.png`).
- Changed: `scripts/run/perfil.gd` (one section with one field), `quien_sigue.gd` (one more question while drawing), `run_kind.gd` (its table), `run_save_keeper.gd` and `party_save_keeper.gd` (`landed_with`), `run_snapshot.gd` (a row), `scripts/npc/npc_keeper.gd` (`ways_take`), `scripts/run/libreta_keeper.gd`, `scripts/levels/rumbo_post.gd`, `scenes/ui/rumbo_words.gd`, `scenes/shell/summary_screen.gd`, `scenes/shell/game_shell.gd` (hangs the keeper), `resources/hud_text.tres`, `tests/helpers/run_bot.gd` (`tin` in `--meta-parts`).
- About 1,500 lines with tests, texts and documents, in two pull requests: first the tin, the swap, the last page and the bot's table (about 1,050), then the road: the number, the arrow and its page (about 450). Between them the game is whole, since the forks offer the right island nine times in ten with no help. For scale: the points were 568 (#161), the shovel's pit 1,225 (#211), the grave 1,971 (#330).
- The buried finds of today stay as they are: the tin takes nobody's place.
- It is a gift from one run to the next, so it counts for the 65% a careful player with everything may win at most: task 3.5 measures it before it merges.
- One more section in the profile, whose version stays 1: a game from before keeps the section without reading it.
- No new autoload and no new sound.
