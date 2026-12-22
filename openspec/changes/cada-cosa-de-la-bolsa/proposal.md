## Why

The owner asked for the item icons to be looked at one by one: they are the art a player reads all the time, in the bag, on the ground and in the hands. Many needed their name to be understood. The cups of water were one grey tub, the jerrycan was a dark blue notch, the compass read as a phone, the sea charts as a flag, the bird's eggs as a molar, and a cooked iguana as a log.

## What Changes

- **72 icons drawn new**, the first half of the items by name (`agua_de_piscina` to `libreta_ramon`): each with a clear silhouette, at least four tones lit from the top left, and one telling detail (the drop on the water pouch, the two needles of the compass, the seeds of the guanábana).
- **Families that look like families.** Boiled and swimming-pool water in one glass, the one the other waters have, told apart by the water; the broken bottle in the rum's amber glass; the jerrycan with its mouth shut and open; the lamp lit and dry; books and letters each with a cover or a stamp of its own; the raw animal and its cooked one in other colours.
- **A tool of our own.** `tools/art/bag_icons.py` holds every drawing as rows of palette letters and paints them. No pack is needed for them any more; the driftwood and the kitchen knife stop using Kyrise and DawnLike.
- **Two icons stay**: the torn page of the patrol's logbook and the sheaf of dry grass, which already read at once.
- The rule for icons allows one thing more: a wire, a string or a wisp of steam may be a bare black line of 1 px.

## Impact

- Specs: `art-pass`.
- Files: `game/assets/art/items/`, `tools/art/fixes/items/` and their `License.txt`, `game/assets/CREDITS.md`, `tools/art/bag_icons.py`, the manual capture `capture_inventory_hud` (new option `--lay`).
- Looks only: no item's data, weight, use or place moves. No palette colour is added or taken.
