# Proposal: la-travesia

## Why

On 2026-12-08 the owner asked for a redesign of the game, its story, its loop and its HUD, and then for a playable version of the best suggestion, with the questions asked after it can be played ("dont stop working till you have a playable version of your proposal"). The design review of 2026-12-07 measured what is wrong: a run is two islands, nothing makes a party stop after island 1, the sea pays out water, nothing but thirst can kill, co-op is cheaper per head, and island index changes nothing. The story audit of the same day found that the player has no stake, no arc and no ending, and the HUD never shows the raft, the run or how fast a meter is moving.

## What Changes

The redesign is **La travesía**: the run is one measured journey of 90 miles, and the miles are the spine of the story, the HUD and the difficulty. The raft is the party's shared body: every crossing wears it, every stop mends it. All numbers are provisional starting points.

**The journey** (new capability `journey`)
- `game/resources/journey.tres` (`JourneyData`) names the run's stops and their miles: sandbar 0, coast cay 6, then four reef cays at 20, 35, 50 and 66, and land at 90. `Journey` reads it (stage, act, miles). The owner said to repeat reefs until other chains exist; another chain is a data edit.
- Island travel follows the journey: island `n` leads to island `n + 1`, and leaving the last one is the final crossing, which lands the party and ends the run as a win.

**Pressure** (crossing, survival-meters, island-generation)
- *Las amarras.* Every arrival loosens the beached raft's lashings: 30 integrity, plus 5 per ramp stage. A launch warns under 50 and is refused under 30 ("La balsa no aguanta otro viaje."), so two skipped stops strand a raft that one mend (1 driftwood, 1 rope) would have saved. A reef always holds the materials, and a raft that cannot be mended can be rebuilt, so one player is never stranded.
- *The sea stops paying.* Coconut flotsam weight 3 to 1 and plank 2 to 0.5.
- *Hunger costs.* At 0 hunger, health drains 0.2 a second (never the last stand's cause in the first 30 minutes of a run: hunger empties in about 33).
- *The ramp.* By `Journey.stage`: crossings get longer and roll more rocks and sharks, reef coconuts and the seep thin out, the reef's sharks grow by one from stage 3.
- *Per head.* Island consumables scale ×(1 + 0.6 per extra player), the seep gives 2, 3, 4, 5 cups, and the raft asks 2 more driftwood and 1 more rope per extra rider.

**The story: la libreta** (new capability `libreta`)
- A run opens on a paper card: who you left, and what you promised them. The promise is drawn from the run seed.
- Each island reached writes one line in the balsero's notebook (*la libreta*), shown on arrival and kept. The final landing reads the libreta back as the ending card; a death shows it unfinished in the summary.
- The last line of the last run is left on the sandbar for the next balsero, so runs talk to each other. It is kept in `user://perfil.cfg`.

**The HUD** (ui-shell)
- A journey row: "Milla 20 de 90" with a pip per stop and the act's name on arrival.
- A raft chip, always on screen once the party has a raft: integrity over its maximum, its fittings, orange under 50, red under 30.
- Meter trend marks (one or two small arrows when a meter is falling fast or rising), and Calor and Ánimo rows that hide while they are at rest.
- Teammates show thirst beside health.

## Solo

Everything works, is winnable and is tested with exactly 1 player, offline. A lone player can always mend or rebuild; per-head scaling is ×1 for one player; the libreta, the journey row and the raft chip read only what that player's game already holds.

## Capabilities

- New: `journey`, `libreta`.
- Modified: `crossing` (lashing wear, launch refusal, flotsam weights, ramp), `survival-meters` (hunger drain), `island-generation` (journey travel, per-head scaling, ramp), `ui-shell` (journey row, raft chip, trend marks, conditional rows, teammate thirst), `endings-progression` (landing card).

## Impact

- Built on PR #134's branch (the reef generator), which this change merges.
- Tests that pin a two-island run, the old flotsam weights or the HUD's rows are re-pinned with reasons.
- Not here: bigger reefs (review rows 4 and 5), night raids, the tide, NPCs, companions, keepsakes. They are in the redesign doc as the next changes.
