# Proposal: mar-de-luna

## Why

The harsh review of 2026-12-12 (main 8edb713) found that the crossing, the game's core loop, is mostly played blind. A raft launched by day from a patrolled island is seen, so the run bot launched 71 % of its careful crossings, 74 % of its novice ones and 75 % of its four-player ones at night. At night `NightDarkness` lays the island's dark (`darkness` 0.8, `night_sight_tiles` 2.5) over the crossing's whole world: the review's frame `03_crossing1_night_black.png` is a black screen with a small pool round the raft, and no rock, debris or floating piece can be seen until it is about a tile from the deck. Lane beats come down from the sea's north edge 5 s ahead, but only a rider at the bow on lookout gets them called; a lone rider who paddles or ties down gets nothing. GAME_DESIGN §8 promises that every beat is warned before it lands and that a solo crossing is played, not watched. By night that promise does not hold, and the cutter, act 1's boss, is a dark shape in a black frame (`05_cutter_crossing_clipped_lines.png`).

## What Changes

- **The sea's night is moonlit.** A rider at sea (their crossing under way) has a lighter night than the island's: `sea_darkness` 0.45 and `sea_night_sight_tiles` 6 (data in `light_tuning.tres`). On an island, ashore waiting, or once the crossing ends, the island's night is unchanged: fire and lamps keep their worth there.
- **What comes down the lanes glints.** Each rock, debris and floating piece on the sea is drawn clear of the dark with a margin (`glint_tiles` 0.75), so it reads 5 s ahead at night as it does by day. A taken piece stops glinting.
- **The cutter lights itself.** Its hull and the band its beam lays down the sea (points every `beam_glint_step_tiles` 2.5) are clear of the dark, so its sweep can be read and dodged at night.
- **The last crossing's shore lights glint**: the true lights for every rider, the false ones for the rider who sees them.
- **A lamp never loses its pool to glints.** Lights go to the shader as own sight, fires, lamps, then glints, and only those whose pool reaches the screen are sent (cap 24).
- The crossing capture tool takes `--night` and adds a cutter frame.

No rule changes: the host never asks what a player could see, the lookout still calls lane beats early, the patrol and the cutter still see a lit raft, and nothing is sent.

## Solo

Works with exactly 1 player, offline: the darkness is drawn by each peer for its own player, from state that peer already has. 1-player tests in `test_mar_de_luna.gd`.

## Capabilities

- Added: `weather-daynight` (a moonlit night at sea, and what glints through it).

## Impact

- `scripts/light/light_tuning.gd` and `resources/light_tuning.tres` (`sea_darkness`, `sea_night_sight_tiles`, `glint_tiles`, `beam_glint_step_tiles`).
- `scripts/light/night_darkness.gd` (`target_darkness`, `ridden`, `sea_glints`, `screen_lights`; `world_lights` takes the crossing and orders glints last).
- `scenes/crossing/crossing.gd` (`ridden_by`), `scenes/crossing/crossing_cutter_look.gd` (`glints`), `scenes/crossing/false_shore_view.gd` (`glints`).
- `tests/manual/capture_crossing.gd` (`--night`, `crossing_cutter.png`).
- Network: none. Drawing only.
