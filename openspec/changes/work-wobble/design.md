# Design: work-wobble

## Context

A timed interaction is an `InteractionHold` on the player's body, run where the world is authoritative (solo, the host). The HUD's `InteractPrompt` times the same press with a `PressTimer` on every peer for its ring. A build is different: its interactable is instant, and `Crafter` adds to `BuildSite._progress` while the player stays (and, on a staged site, holds); the host pushes that progress to the clients every 1/120 of the build. `StructureLook` and the pick-up's `Look` draw the things; both set their sprites' `offset` each frame and never their `position`.

## Decisions

- **D1. One view per peer, in the world.** `WorkFx` is a `Node2D` under the `DayNightTint` (so the night tints the chips too), in `art_view`, freed with the tint. It is not a child of each structure: nothing in a structure's scene changes, and a new structure needs no line.
- **D2. Three sources, one list.** Each frame it builds the list of things being worked: (a) every body's `interaction_hold` with a target, progress above 0, not completed, and a hold time above 0; (b) this peer's `InteractPrompt.held_target()`, new and read-only, so a client's own hold lands at once; (c) every `BuildSite` of this peer's world whose `progress()` rose in the last 0.3 s. (a) and (b) name the same interactable on the host, so they count once. A site's first sight only seeds its progress.
- **D3. Ticks by time worked.** Seconds worked without a break are kept per thing; `WorkFxTuning.ticks_between(before, after)` says how many beats the frame crossed. A thing that stops being worked is forgotten, so the next hold lands its first tick soon again.
- **D4. The wobble moves sprites, never nodes.** It shifts the `position` of the `Sprite2D` and `AnimatedSprite2D` children of the thing's `Look` (the interactable's own, or its parent's) and puts them back. The structure, its interactable, its shadow and its light do not move, so reach, picking and the palm's nest point read the same. A player's or a creature's look is never wobbled (the net in hand, the ground craft point). Three whole-pixel beats, no easing: the art is pixel art.
- **D5. Chips are drawn, not nodes.** Up to 48 small records moved and drawn in `_draw` as 1 px squares.
- **D6. The tick is placed.** `AudioManager.play_sfx_at` with a pan from the work's side of this peer's player and a level that falls to -14 dB at 16 tiles; past that nothing is played. A sound the bank does not list is left out without a warning.
- **D7. `ticked(at, material)`** is emitted for every tick, with or without "Reducir destellos". `radio-de-faena` listens to it.
- **D8. Numbers and materials are data** (`work_fx_tuning.tres`, rows of `WorkFxRow`); `problems()` refuses a wobble above 2 px and a prompt id in two rows.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources for this change. No code, data table, number or text is copied from any game.

- **Don't Starve Together**: the project's DST study has the row "Work wobble and chips" (worked objects react on each work action and throw debris). `docs/REFERENCE_DST.md` has no entry on work feedback and no wiki page was read for it. Borrowed: the idea that each unit of work, not only its end, is shown on the thing worked. Our twist: our work is a held button with no swings, so the beat is a clock, and the same beat is shown on a build whoever works it, from the progress the host already shares. Rejected: screen shake on a heavy blow (the owner rejected camera shake), and per-swing damage numbers.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: sources not read here. They are turn-based with instant actions; the project's documents record nothing from them about work feedback. Open reading task: tasks.md 4.3.

## Risks

- A client's site progress arrives in steps of 1/120 of the build; a 60 s build steps every 0.5 s, more than the 0.3 s linger, so its ticks on a client come in short runs, not on the beat. A longer linger would keep ticking after the work stopped. Listen and tune `site_linger_s`.
- Two things worked at the same spot share one panner on the side bus (patrol-sounds); the later tick's side wins for both.
- A look that one day animates its sprites' `position` would fight the wobble; today none does.
