# Proposal: rope-refining

## Why

A raft takes 3 ropes and every mend and fitting takes one more, and rope only comes from what the island happens to lay (traps, wrecks). A reef with a poor roll can leave a careful player one rope short with nothing to do about it. The study's "Torcer soga" (engagement review, wave 1) asks for the first item recipes: junk refined into raft parts for time and energy, so a bad roll becomes a slower road, not a dead end. Today the bench lists no item recipe at all.

## What Changes

- **Three bench recipes** (data, `game/resources/recipes/`):
  - *Torcer soga* (`rope_twist`): 2 dry grass → 1 rope, 20 s, 0.5 energy per second (10 in all).
  - *Trenzar trapos* (`rope_braid`): 2 rags → 1 rope, 15 s, 0.5 energy per second.
  - *Rajar madera dura* (`wood_split`): 1 hardwood → 2 driftwood, needs a blade (1 use), 15 s, 1 energy per second.
- **Bench work can cost energy.** A bench recipe with a work cost (`work_energy_per_s`, already on `RecipeData` for build sites) charges each second worked. With no energy the craft goes at the recipe's slow-work factor (a quarter speed) and costs no energy, so it always finishes. A recipe with no work cost is timed exactly as before.
- **Scavenging stays faster.** The slowest rope find is a 4 s hold; twisting one takes 20 s, energy, and two finds (and the grass is also the fogatica's tinder, so a twisted rope is a fire not lit).

## Solo

One offline player gathers the inputs and holds the craft at a bench alone; nothing here needs a teammate. Tested with exactly 1 player, offline (`test_rope_refining.gd`). There is no networking of its own: bench crafts already run on the host through `CoopSession.craft`.

## Numbers (provisional, all data)

| Recipe | Inputs | Output | Time | Energy |
| --- | --- | --- | --- | --- |
| `rope_twist` | 2 dry grass | 1 rope | 20 s | 10 |
| `rope_braid` | 2 rags | 1 rope | 15 s | 7.5 |
| `wood_split` | 1 hardwood, a blade (1 use) | 2 driftwood | 15 s | 15 |

With no energy each takes four times as long.

## Calls made without the owner (review after playing)

1. Dry grass stands in for palm fibre: it is the only fibre the islands lay today.
2. Refining happens at a workbench, as every item recipe does. The reefs have no bench, so on islands 3 to 6 a player refines only what they carried to a bench earlier, or not at all. A ground version (as the fogatica) is an open task.
3. Rags and hardwood are not laid by any island yet; rags come from buried caches (`tool-verbs`). The two recipes are ready for when their inputs arrive.
4. The study's patch strips (from a tire) and bailer (from a jug) need items that do not exist; they are left for the changes that add those items.
5. The craft list does not show the energy cost; the recipe's description says it tires you.
