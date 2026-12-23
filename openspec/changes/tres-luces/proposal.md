> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 5). It goes right after `donde-caimos`, whose places it lets you choose between. Written on 2026-12-23 against main at `82bae3e0`; check the file names again before starting.

## Why

`donde-caimos` puts four mornings behind the beach, and the run's number picks which one you walk into. But the last crossing ends with ten seconds in which nobody does anything: the cutter has gone, the reef has not come, and the raft goes straight on because there is nowhere else to go.

Those are the seconds in which you finally see it. So there should be something to look at, and something to decide that is not about staying alive.

## What Changes

- **The coast comes up**, the first land of the trip that is not a cay, with **three lights** on it that do not flicker: one to the left, one ahead, one to the right.
- **Each gives one hint**: fresh-cut grass, masts clinking, a smell of coffee, fancy barking. A place you have already landed at is called by its name, on your own screen.
- **You paddle for the one you like.** A mark sits under the light the raft is making for, and once it is there you may let go: the raft goes on by itself. Eight seconds before the reef the other two go out, and the gap in the rocks is in front of yours. You land there.
- **Doing nothing goes straight on**, and lands too. No light is better, quicker or safer than another: it is a choice about where you want to have breakfast.
- **The last crossing is 10 seconds longer**, for everybody and whatever they choose. The Gulf Stream lets go of the raft when the coast comes up, and those ten seconds take nothing from whoever is already swimming.
- **With friends** the paddles decide, as they always have. On two rafts, the first to choose chooses for everybody, and the second sees one light: the place where the others went.
- **No lights with the Miami fisherman**: whoever is towed goes where the rope goes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crossing`: ADDED "Three lights on the coast"; MODIFIED "The Strait", "False lights", "The Miami fisherman on the Strait", "The Gulf Stream on the final crossing", "Paddling", "Tarp sail".
- `endings-progression`: MODIFIED "A place behind the beach" (as `donde-caimos` left it: the light decides).
- `coop-networking`: ADDED "The light on every peer"; MODIFIED "The same place on every peer" (as `donde-caimos` left it: set when the first light is settled).

## Impact

- New: `scripts/crossing/three_lights.gd` (the light the raft is making for, when it is settled, whose hint), `scenes/crossing/coast_view.gd` (the coast and its lights) with three sheets drawn already (`docs/v2/art/tres-luces.md`), seven numbers in `resources/estrecho_tuning.tres`, two lines a place in the `landfall_*.tres` dialogues.
- Changed: `scenes/crossing/crossing.gd` (`lane_of(beat)`, the choice in the play state, the flag), `scripts/crossing/estrecho_pass.gd` and `estrecho_tuning.gd`, `crossing_steer.gd` (which lane it goes back to, on the host and on a client), `crossing_sail.gd` and `crossing_sights.gd` (nothing while the lights are up), `crossing_course.gd`, `crossing_drift.gd`, `false_shore.gd` and `false_shore_view.gd`, `crossing_hits.gd`, `crossing_art.gd`, `sea_signs.gd` (lanes through `lane_of`), `crossing_hud.gd` (the mark, its words, and its two windows lower while the coast is up), `ending_art_data.gd` (`coast_pools`), `night_darkness.gd`, `tests/helpers/run_bot.gd` (`--light=`).
- About 1,250 lines with tests, texts and documents, in one pull request. For scale: the fisherman on the Strait was 2,040 (#288).
- **It makes the last crossing 10 s longer for everybody**: the number goes to the Duet chat in the pull request, with the bot's measure (task 3.5). And it raises the seed's version ("the series", change `la-serie`) if that exists by then, because the same number now gives a longer last sea.
- No new autoload, no new input action, nothing new in the profile, no new sound.
