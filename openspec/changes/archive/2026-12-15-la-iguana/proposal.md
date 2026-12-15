# Proposal: la-iguana

## Why

`docs/BESTIARY.md` row 27 lists the iguana on the rocky key and the storm key: passive by day, it bites if cornered, it is food, and the counter is to come up from behind at noon, when it is sluggish. `TASKS.md` still lists it among the creatures to build, and `iguana_cooked` has sat in the item list since content-batch-3 with no raw iguana and no way to get one. The rocky key has no game to hunt, and the storm key has only what every cay gets from the posts (a crab nest, gulls, a stray dog). Today the only shy prey is the hutía, and its brain (`PassiveFlee`) has no blind side, takes no notice of the hour and never fights back.

## What Changes

- **The iguana as data.** A new creature file `creatures/iguana.tres` (category LAND, behaviour PASSIVE_FLEE, disposition PASSIVE): 10 health, 8 damage, a sight of 5 tiles, faster than a walk and slower than a run, a leash of 9 tiles, a catch by hand (a 1 s hold) or with the cast net or the snare in hand (no hold), and 1 raw iguana as loot when caught or killed.
- **A blind side, a noon and a bite for the shy-prey brain.** `PassiveFlee` reads four new `CreatureData` fields and the existing attack fields, so the hutía's file keeps its ways and the iguana needs no script of its own:
  - `look_round_s`: while it rests, it faces left or right and turns to face the other way every few seconds (4–8 s for the iguana).
  - `rear_sight_factor`: while it rests, a player behind it (on its tail's side) is noticed only within this share of its sight (a quarter for the iguana: a tile and a quarter behind, against 5 tiles in front). Once it flees it sees all round.
  - `midday_factor`: from 10:00 to 16:00 its sight, its speed and how often it looks round shrink to this share (half for the iguana), and it rests in a new state, BASK. At noon, from behind, a walker can get within reach of the catch unnoticed, and at no other hour or side can they.
  - `notices_crouching`: crouching, crawling or diving hides a player from the hutía, but not from the iguana. Its counter is the side and the hour, not the crouch.
  - A creature of this brain that has damage turns at bay when cornered (no step left to take), a new state BAY. It does not cower. It faces the nearest player it notices, winds up for 0.5 s while they are within its reach, and bites (8 health, the cause `iguana`). It then rests 1.5 s, and flees again as soon as a way opens. Tired at its leash, it still cowers and does not bite. A blow from someone it had not noticed makes it notice them.
- **Where it lives.** A creature post rule, appended last so no other island's posts move, stands 2–3 iguanas on rock, dune or scrub on every rocky key (standard or quarry) and every storm key, at least 6 tiles walked from the landing. They are the storm key's first creatures of its own.
- **Food.** A new item `iguana_raw`: 20 hunger raw, with the same 30% chance as raw hutía of poison (20 health over 30 s). It cooks into the existing `iguana_cooked` (35 hunger) in 25 s at a fire, and the pot takes it as meat.
- **Seen and noted.** Its album sight line ("It has seen more rafts than you have"), codex text and hint, and its libreta note. The note's perk marks an iguana while it basks.
- **Drawn.** A side-on hand-drawn sheet: idle, move, bask (flat, eyes shut), bay (head up, jaws open) and cower, mirrored by its synced facing, so every peer sees which way it looks. A hand-drawn raw iguana icon.
- **The run bot** steps away from an iguana at bay, as from a pinching crab, and does not hunt iguanas (it does not hunt hutías either). The rocky key's and the storm key's bands are measured with iguanas against without (a table switch that leaves out a post rule's creature).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `creatures-ai`: the iguana; the shy-prey brain's blind side, noon, crouch rule and cornered bite as data; the iguana's posts.
- `crafting-inventory`: raw iguana (food, its cooked form, the pot).
- `art-pass`: the iguana's frames and the raw iguana icon.
- `ui-shell`: the iguana's album line and libreta note.

## Impact

- New: `resources/creatures/iguana.tres`, `resources/items/iguana_raw.tres`, the art (`assets/art/creatures/iguana.png` + `iguana_frames.tres`, `assets/art/items/iguana_raw.png`, their hand sources and recipe rows), tests `test_la_iguana.gd`, `test_la_iguana_solo.gd`, `test_la_iguana_net.gd`.
- Changed: `scripts/data/creature_data.gd` (four fields), `scripts/ai/passive_flee.gd` (BASK, BAY, the blind side, the noon, the crouch rule, the bite, the startle), `scripts/ai/creature_world.gd` (whether it is noon), `resources/creature_posts.tres` (the iguana row, last), `resources/apuntes.tres`, `resources/caldero.tres`, `assets/art/creatures/creature_art.tres`, `tests/helpers/run_bot.gd` and the bot table, `docs/BESTIARY.md`, `docs/ISLANDS.md`, `docs/ITEMS.md`, `docs/CONTENT_MANIFEST.md`, `TASKS.md`.
- The hutía is unchanged: every new field defaults to its old behaviour, and a creature with no damage cowers when cornered, as before.
- Networking: nothing new. The brain runs on the host; position, facing, state and windup already reach every peer, and the bite goes through the meters' existing sync.
- The rocky key and the storm key get slightly harder only for a player who corners an iguana, and gain food for one who learns the counter, so their run-bot bands are measured again.
