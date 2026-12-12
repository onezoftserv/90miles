# Design: primera-hora

## Context

The first hour already has good bones (the promise card, the hut note, one launch rule said by the row, the clock and the prompt). The review's findings here are places where a line or a rule contradicts what the player was told: the goal row reads the recipe in dictionary order while the site works stage by stage; the seen launch punishes a press the prompt warned about; two creature texts teach rules the AI does not follow; and the vigilance clock counts the wait the row asks for.

## Decisions

- **The row follows the stage.** `BuildSite.stage_missing_items()` is what the site's prompt lists, so the row reads the same source: the first item in recipe order that the stage being worked (with the ones before it) still lacks, counted against what those stages need ("Arma la balsa: 1/2 sogas" for the deck's second rope). All of it in hand is "Lleva to' pa' la balsa"; all of it in is "Dale a la balsa: P%" (the whole build). A site without stages keeps the old reading.
- **Confirm, don't punish, and don't forbid.** A seen launch never started anyway; what hurt was that one press brought the boat. Now the first press in the boat's sight is a refusal with its own line, nothing spent and no spot. A second press within 6 s (a held launch takes about 1 s) is the old seen launch, spot included, so the rule still exists for anyone who insists. The window is per peer, on the host's island clock. The run bot never presses while seen, so its runs do not change.
- **One rule for waiting.** `Objective.launch_waits` moves into `LaunchSight.waits_for_dark(session, point)`. The stay clock reads it at the first beached raft: while a boat would see a launch there by day, the clock holds. At night (the light covers only its cone) and in a squall (patrols in port) the party could leave, so the clock runs. Vigilance now measures the time a party could have left and did not, which is what la-vigilancia meant to punish.
- **Honest texts.** The first lesson names the day rule (water and smoke), within the album's 70-glyph bubble. The soldier's hint names his speed and his tracks; a test keeps it true against `soldier_chase_tiles_s` and `RUN_SPEED`. The second level's call keeps the official register and announces the sweep it brings.
- **Not now.** Footprints on the sand and a soldier's bark when he reads tracks need drawing and a synced cue; the coast cay's dawn exit and first-night set piece are design changes. They stay in the review's list.

## Reference games

- Brogue CE, `Movement.c` `playerMoves`: before a step into fire, lava or a known trap the game asks to confirm. Borrowed: a known-deadly action takes a second, deliberate press.
- DCSS, `player.cc` `check_moveto` (and `check_moveto_terrain`, `check_moveto_trap`): it prompts before moving onto dangerous terrain. Borrowed the same way; rejected a yes/no dialog, since a real-time co-op game cannot pause on one, so the confirm is the same press again.
- Shattered Pixel Dungeon, `EntranceRoom.placeEarlyGuidePages` and the guide's pages: the first lessons are true and placed where they are needed. Borrowed: the first sighting's line teaches the rule that applies at that moment.
- Don't Starve Together, wiki page "Hound": the attack warns with escalating growls before it comes. Borrowed: the patrol's tightening says what it brings (a search of the coast) instead of a threat that does not happen.

## Risks

- Tests that launched by day in one press now press twice; any missed would fail loudly (seen count 0).
- A party that skips whole nights now meets vigilance later than before; la-vigilancia's thresholds (300 s, 420 s) now read as night time with a raft, which is what the wait for the dark leaves.
