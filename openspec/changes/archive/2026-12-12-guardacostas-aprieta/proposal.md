# Proposal: guardacostas-aprieta

## Why

The owner played a run by hand on 2026-12-11 and said: "is too easy to escape the coast guard". The data says why. A player runs at 6 tiles/s (`MovementModel.RUN_SPEED`) and a shore soldier chased at 5; it saw 6 tiles by day and 5 at night; and a capture needed 2 s of unbroken touch within 1 tile. A spotted player ran in a straight line and was free 3 s later. The archived change `guardacostas-capture` designed it so ("a runner outruns a soldier"); the owner's played run overrules that.

## What Changes

- **The soldier is faster than you.** `soldier_chase_tiles_s` 5 to 6.5. A soldier that sees you gains 0.5 tiles a second on a run over open ground. You do not outrun it.
- **It sees farther.** `soldier_day_sight_tiles` 6 to 8, `soldier_night_sight_tiles` 5 to 6. The cones keep their widths (120° and 60°).
- **It grabs sooner.** `capture_touch_s` 2 to 1.
- **It searches wider.** `point_search_tiles` 2 to 3.
- **It runs straight at you over open ground** (`search_capture.gd`). The tests showed that the numbers alone did not make it faster: walking cell by cell it stopped at every cell centre and waited up to 0.5 s for each new path, which came to exactly a run's 6 tiles/s at 30 and 60 ticks a second. In a chase it now steps straight at its target while the line between them is ground it can stand on, and walks a path only around what is not.
- **How you get away** is unchanged in kind and now the only way: do not be seen; break its sight (cover, a decoy, the water, distance gained before it spots you); and move on from where it lost you before it searches there.

All five numbers are in `game/resources/creatures/patrol_boat.tres`. No new state, signal or autoload.

## Solo

Every rule works with exactly 1 player, offline: the soldier's chase, sight and search do not read the party size. Two 1-player cases on the real sandbar are in `test_capture_solo.gd` (caught in the open; hides, moves on and is not found), and three lone-player cases are in `test_search_capture.gd`.

## Capabilities

- Modified: `creatures-ai` (ADDED "Shore soldiers outpace a runner", "Shore soldier sight lengths", "Breaking a shore soldier's sight").

## Impact

- Changed: `patrol_boat.tres`, `search_capture.gd` (the chase's straight run), seven test files re-pinned or rewritten, five new cases.
- The main spec `guardacostas-stealth` ("Soldier sight", scenario "Outrunning a soldier") still carries the old numbers and the old rule. This change adds requirements only, as the lead asked; that text must be brought in line when this change is archived.
- A call of 2026-11-15 is reversed: "a 6 tiles/s run beats its 5 tiles/s chase".
