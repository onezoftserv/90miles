> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 5). It needs none of the other v2 changes; `tres-luces` goes right after it. Written on 2026-12-23 against main at `82bae3e0`; check the file names again before starting.

## Why

Landing is what the whole trip is for, and from the second time on it is the same page. Four endings, each with one picture and three ways of telling it (`cada-llegada-su-cuento`), and who gets which depends on who is left alive: whoever lands alone a fourth time reads *Solo* again word for word, and has seen the same telephone every time. The endings are good. What never changes is Florida, which is a beach, then a card.

This puts something behind that beach: a golf course, a marina, a coffee window, a beach for dogs. In each one, somebody in the middle of their own morning who was not expecting anybody.

## What Changes

- **Four places to land**, one a run, by the run's number, so everybody aboard and everybody with the same number gets the same one.
- **The shore first, then the place.** You touch land as today, in what you came in, with who came. Then, once the shore has been touched, three more pages: what is behind the sand, and what happens with whoever is there. They never fall between a loss and what is said of it. One line of the endings changes, in the third telling of *Solo*, which had left the beach already.
- **Its own picture**, with you and your people standing in it, in your own looks, beside whoever's place it is.
- **Two small scenes for each place**, and the second time you land there it is always the other one.
- **It is kept**: the first time in each place is a prize on the run's last screen, and "Finales" in Recuerdos lists the ones you know.
- **Solo** and with friends it is the same page, with no line that says "you" or "all of you".

Choosing where to land, between three lights, is the change after this one (`tres-luces`). This one lands you in the middle one.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `endings-progression`: ADDED "A place behind the beach", "The places you know"; MODIFIED "The ending's picture", "Run log" (as `la-bitacora-larga` leaves it) and "What the run won" (as `el-premio-en-la-mano` leaves it).
- `coop-networking`: ADDED "The same place on every peer".
- `art-pass`: ADDED "The places' pictures".

## Impact

- New: `scripts/run/landfall.gd` (the four, what the number deals, whose lines), `resources/dialogue/landfall_{golf,marina,ventanita,perros}.tres`, `assets/art/endings/landfall_{golf,marina,ventanita,perros}.tres` with one sheet each, two look files in `scenes/npc/looks/` with five parts (everybody else is painted in their place's sheet); all of it is drawn already, in `docs/v2/art/`.
- Changed: `scenes/crossing/crossing.gd` (the flag, in `_finish`), `scripts/run/ending_scene.gd` (the `place` slot), `run_summary.gd`, `scenes/shell/summary_screen.gd`, `libreta_ending.gd` (a second picture), `scripts/art/ending_art_data.gd` (one field and a loader by id), `ending_prop_data.gd` (`host`), `scenes/shell/ending_picture.gd` (the depth of the flat things), `scripts/run/lifetime_counts.gd`, `recuerdos_keeper.gd`, `run_prize.gd`, `scenes/shell/recuerdos_screen.gd` and `.tscn`, one line in each of the four landing scenes, `tests/hooks/pre_run.gd`.
- About 3,200 lines without the documents (the draft of 2026-12-23: 325 of code, 925 of tests, 1,975 of dialogues, picture files, recipes and translations), in two pull requests: the pages and what is kept, told over the ending's own picture, and then the four pictures. For scale: the endings' five pictures were 2,517 (#239), the ending at the family's house 1,465 (#357).
- Nothing of an island or a crossing is dealt differently, and no difficulty moves. A number brings a place it did not bring before, so this raises the seed's version ("the series", change `la-serie`) if that exists by then.
- No new autoload, no new resource folder, no new field in the profile.
