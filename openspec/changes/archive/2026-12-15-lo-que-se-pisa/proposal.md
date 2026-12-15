# Proposal: lo-que-se-pisa

## Why

`docs/BESTIARY.md` lists hazards you step on: fire ants on the dunes and the stingray in the shallows. Neither exists, and the tire sandals (`los-erizos`) protect against one hazard only. `TASKS.md` (content-batch-1) asks for both with a sandals `NEGATE` counter.

## What changes

- **Fire ants** (`hormigas`, *hormigas bravas*): a mound on DUNE ground on the coast cay, reefs and rocky keys (1–2 an island, one more from stage 4). A barefoot step: 2 damage and their venom (POISON draining 10 health over 20 s, never the last point). Tire sandals worn negate it.
- **Stingray** (`raya`): buried in the reef SHALLOWS (1–2 an island, a tile off the shore). A walking step: 10 damage and bleeding. Crouching or crawling through the shallows (shuffling the feet) is spared; tire sandals too.
- `StaticHazard` reads the data's `contact_effects` (the venom) instead of the urchins' bleeding when there are any, and a `CROUCHING` → `NEGATE` counter. A player spared while standing on a hazard is spared only while they stay on it.
- Own pixel art (mound, ray; idle and strike), album notes in both languages.

## Capabilities

### Modified
- `creatures-ai`: "Hazards you step on".

## Impact

`static_hazard.gd`; two creature files, two sheets (`tools/art/fixes/creatures/`), `creature_art.tres`, `apuntes.tres`; new `test_lo_que_se_pisa_solo.gd` (1 player); `test_el_album.gd` steps past the quiet gap a landing sighting leaves.
