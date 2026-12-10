# Proposal: work-wobble

## Why

Holding the interact button on a build, a mend, a harvest, a dig or a take-down shows a ring filling beside the prompt and nothing else: the thing being worked does not react, and a teammate hammering at the raft across the beach looks like somebody standing still. The study's "Work wobble and chips" row ("work visibly lands") asks for the smallest possible answer: every beat of the work, the thing moves a pixel and throws a few chips.

## What Changes

- **A tick every beat of work.** `WorkFx` (one per peer, in the world under the day's tint) finds what is being worked on this peer and lands a tick 0.12 s into the work and every 0.45 s after it. A tick:
  - shifts the worked thing's sprites 1 px to one side and 1 px down, then 1 px to the other side, then home, in 0.14 s;
  - throws 2 or 3 one-pixel chips in the material's colour, which rise, fall and are gone in 0.36 s;
  - plays the material's tick from the side the work is on, quieter with distance (silent past 16 tiles).
- **Materials are data.** `game/resources/work_fx_tuning.tres` lists three: wood (building, raft work, taking down, ground crafting, knocking a coconut, forcing a lock, kicking a nest in), sand (digging a cache with or without a tool, stamping out a smoulder) and leaf (a held pick-up, prying with a tool, climbing a palm, untangling the net). Each has its prompt ids, its master-palette colours and its sound. Work whose prompt id no row lists (talking, dragging, freeing, taking water, the rites, launching) shows nothing.
- **Three generated ticks**: `work_wood`, `work_sand`, `work_leaf`, made by `tools/audio/sfx.py` from `tools/audio/sounds.json`.
- **No camera shake.** The owner rejected it; the camera is never touched.
- **"Reducir destellos"** turns the wobble and the chips off; the tick is still heard.
- **Drawing and sound only.** It reads the hold each body already has, this peer's own prompt and each build's shared progress; it writes nothing to the run, adds no synced property and no RPC, and draws its random numbers from its own generator.

## What each peer sees

- Solo and the host: every player's timed hold and every build.
- A client: its own timed holds (from its own prompt) and every build and raft job (their progress is already synced). A teammate's short hold on something that is not a build (a harvest, a dig, a take-down) is not told to clients today, so a client does not see it land. Telling them needs a synced "working on" state, which is a simulation change and not part of this one (tasks.md 4.1).

## Solo

Nothing here needs a teammate: one player offline sees and hears their own work land (`test_work_wobble.gd`, exactly 1 player).

## Calls made without the owner (review after playing)

1. **The beat is 0.45 s**, with a quick first tick so a 1 s hold still lands two.
2. **"Reducir destellos" removes the motion, not the sound.**
3. **A bench recipe that takes time shows nothing**: its progress is on the host only and its prompt is the crafting list's.
4. **No new work pose for the player** (the study's "a new work swing pose"): that is a sprite sheet job for the art pipeline.
