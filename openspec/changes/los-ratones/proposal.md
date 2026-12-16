# Proposal: los-ratones

## Why

`docs/BESTIARY.md` row 31 lists the ship rats (*ratones del barco*) of the shipwreck holds: "`night_thief` indoors, day and night | Steal food; 3 health | Seal food; the galley pot is a rat trap | Three generations born in the hull. They own it." `el-carguero` built the freighter's hull, its galley (the caldero, 3 tins of canned food, 8 nails) and its camp, and left the rats out. `TASKS.md` still lists "the added rows (rats)" as the last creature to build. As built, the hull is the safest larder in the game: nothing on the reef takes food left by day.

## What Changes

- **A new creature, `rata`.** Three or four ship rats live by the freighter's hull, posted by a new row at the end of the creature posts table (`creature_posts.tres`): every shipwreck reef, within 4 tiles of the hull, on land, clear of anything that stands there and of each other. Appended last, the row moves no other island's posts.
- **The land crab's machine, day and night.** The rat runs the `night_thief` brain with no active phases, so it never leaves:
  - Every 30 s it takes one food item lying on the ground, and runs off with it.
  - It never takes a sealed tin (`canned_food`): a new `spared_item_ids` list on `CreatureData`. Food in a tin, or packed in an inventory, is safe.
  - It keeps to its nest: a thief with `prowl_tiles` (6 for the rat) wanders and seeks food only within that many tiles of the cell it was posted on. The land crab keeps 0 and roams as before.
  - It never steps into a fire's light, and runs out of it.
  - It nips a player who stays next to it, as the crab pinches: at most three times in its life.
- **The galley pot is a rat trap.** A player who holds the galley's caldero can clap it over a rat within 1.5 tiles (a 1 s hold, prompt "Tapar con el caldero"). The rat is gone, and what it carried goes into that player's pack. The rat's INTERACT counter names the caldero (`CreatureCounterData.item_ids`, read for the first time by a creature's own interaction), so with anything else in hand there is no prompt.
- **Words and art.** Album lines, codex text and hint, and a libreta note (apunte) in Spanish and English; a hand-drawn 8-frame sheet with its recipe in `tools/art`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `creatures-ai`: ADDED "Rats in the freighter's hull".

## Impact

- Code: `CreatureData` (`spared_item_ids`; `prowl_tiles` read by the night thief), `night_thief.gd` (spared food, the prowl, the catch), `creature_handle.gd` and `creature.gd` (an INTERACT counter that names items needs one in hand).
- Data: `creatures/rata.tres`, `creature_posts.tres` (one row, appended), `apuntes.tres`, `hud_text.tres` (`trap_rat`), `creature_art.tres`.
- Art: `tools/art/fixes/creatures/rata.png`, `creature_sheets.json`, `game/assets/art/creatures/rata.png` and `rata_frames.tres`, both `License.txt` files.
- Tests: new `test_los_ratones.gd`, `test_los_ratones_solo.gd` (1 player, offline, through the shell), `test_los_ratones_net.gd`; the four tests that pin the end of the posts table gain `rata`, each with a dated comment.
- Docs: `docs/BESTIARY.md`, `docs/ISLANDS.md` (the shipwreck reef's "Built as"), `TASKS.md`.
- No new autoload, no new brain, nothing in `backend/`.
