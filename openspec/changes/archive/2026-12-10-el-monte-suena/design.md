# Design: el-monte-suena

## Context

Every peer builds the island from its layout and gives each body a `TerrainQuery` (`body.terrain`); `terrain_at(cell)` is the same on the host and on a client. `RunAmbience` sets the sea, wind and night loops from place, phase and weather, all centred. patrol-sounds added a side bus (`EfectosLado`) with one `AudioEffectPanner` for placed one-shots.

## Decisions

- **D1. `ShoreEar.read(terrain, cell, tuning)` is pure.** One pass over the (2 × reach + 1)² tiles around the listener returns a `Reading`: tiles to the nearest sea tile, the sea's lean (the sum of unit vectors to every sea tile, each weighted 1/d², over the sum of the weights: a vector no longer than 1), tiles to the nearest lagoon tile, and the share of growth within `green_tiles`. 625 lookups at reach 12.
- **D2. Read on a new tile only.** `MonteAmbience` keeps the reading until the player's cell or terrain object changes; the levels step by tile and each loop's fade (1.5 s for the surf, 2.5 s for the others) smooths them.
- **D3. The side in steps.** `surf_pan` snaps to 0.05, so a still listener sends one pan and a walking one a few a second.
- **D4. One bus per panned loop.** `AudioBuses.loop_panner(id, send)` adds `Lado_<id>` under the loop's bank bus the first time; `AudioManager.set_loop_pan` turns it and moves the loop's player there, playing or not yet. Master volume and the death-moment duck (on Ambiente) still reach it. `stop_loops` forgets the sides.
- **D5. Levels are functions on the tuning** (`surf_at`, `surf_pan`, `monte_at`, `lagoon_at`), so tests pin the rule without a scene.
- **D6. RunAmbience is untouched.** The three beds are added on top; nothing a pinned sound test reads has moved.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources for this change. No code, data table, number or text is copied from any game.

- **Don't Starve Together**: the project's DST study has the row "El monte suena" (ambience mixed from the kinds of ground around the player, so water is heard near the coast). `docs/REFERENCE_DST.md` has no entry on ambience and no wiki page was read for it. Borrowed: the mix follows the ground around the listener, not a zone label. Our twist: the surf has a side, because our need is finding the shore in a dark night, and the night keeps the surf at full while it lowers the inland bed. Rejected: a bed per ground type (three are enough for islands this small), and ambience that changes with sanity.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: sources not read here. The project's documents record nothing from them about ambience. Open reading task: tasks.md 4.2.

## Risks

- The steady sea loop may mask the surf's side (proposal call 3). Set by number, not by ear.
- The surf loop is synthesized noise beside a recorded sea; the two may not sit together. A second cut of the CC0 sea recording could replace it by editing the bank and `recordings.json`.
- A big island's interior is silent of surf by design (11 tiles); if players get lost there at night, raise `surf_far_tiles` and `reach_tiles` together (`problems()` checks the pair).
- Each panned loop adds a bus that is never removed (as patrol-sounds' is not).
