## Why

The tourist boat wreck in `docs/ISLANDS.md` §3 lists "a cooler (sealed storage)" beside its tarps, life vests and rum. The mangrove key's sunk tour boat (`lancha_turistica`) lays everything but the cooler, and TASKS keeps "the tour boat's cooler" open among the el-manglar follow-ups. The Stashes requirement already names a cooler among the sealed containers that crabs and gulls cannot open, yet no cooler exists. Our DST notes (`docs/REFERENCE_DST.md`) ask for a cooler that keeps thieves out and slows spoilage to half.

## What Changes

- **The cooler is a second kind of sealed bundle.** It works like the jaba amarrá, with its own numbers:
  - An empty cooler in hand sets down open on the ground with "Abrir" (1 s).
  - A press puts the stack in hand inside, up to 4 stacks, never a keepsake or a secret item.
  - A 1 s hold closes it into one carried slot, the *nevera cerrada*.
  - Inside it, food turns at half the carried pace. Nothing steals from it, nothing counts what is inside, and a fall overboard never takes it.
  - "Abrir" in the bag (1 s) brings out what fits and leaves the empty cooler in the slot, ready to be set down again. No rope or cloth is spent.
  - An empty open cooler is picked up again ("Recoger").
- **Kinds of bundle as data.** `JabaTuning` stays the numbers of one kind. It gains the kind's three HUD words: its put prompt, its tie prompt and its no-room refusal.
  - `jaba_tuning.tres` is the jaba; the new `nevera_tuning.tres` is the cooler.
  - The closed item names its kind (`ItemData.bundle_kind`; none means the jaba's).
  - The open structure's scene names its kind and its look. `jaba_abierta.gd` serves both scenes.
  - Opening, the inventory's spoil clock, the strip's refusal and a lost raft's salvage read the bundle's own kind.
  - The content check refuses a kind that does not fit its item.
- **Food on an open bundle turns.** Stacks lying on an open bundle or an open cooler now turn at the carried pace on the host. Until now they never turned, so a spread rag kept fish fresh for the whole stay.
- **Taking a structure down can name its own verb.** `RecipeData.dismantle_prompt_id` (empty keeps "Desarmar"). The open cooler is picked up with "Recoger", not taken apart.
- **The tour boat's cooler.** The tour boat on the mangrove key lays one empty cooler within 3 cells of it, on every maze-look mangrove key. The row is laid after the starters (`laid_last`), so no starter and no other point moves. The river mouth's passenger launch lays none.
- **A row laid last on its own dice.** Rows laid last share one dice stream in placing order, so the cooler's row on the tour boat, placed before the hideout, moved the hideout's stash. `SpawnEntryData.own_dice` makes a row laid last roll from a seed of its own (the island's pick-up seed, its POI's id, its place in the loot), after every shared row. The cooler's row uses it; the content check refuses own dice on a row not laid last.
- **Own-work art:** two 16×16 icons (the empty cooler with its lid up, the closed one with its latch) and the open cooler's 32×16 ground sheet. Item icons go from 133 to 135.
- **Solo:** one offline player finds, sets down, fills, closes, carries and opens the cooler alone.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crafting-inventory`:
  - ADDED "The cooler";
  - ADDED "Food on an open bundle";
  - MODIFIED "Freshness inside a bundle" (each kind's pace: the jaba 1, the cooler 0.5);
  - ADDED "A structure names its take-down verb".
- `content-data`:
  - ADDED "A bundle's kind" (the item names its kind, and the content check holds the two to each other);
  - ADDED "A loot row laid last on its own dice".
- `island-generation`: ADDED "The tour boat's cooler".

## Impact

- **Code:**
  - `jaba.gd`: the kind of a bundle; opening leaves the kind's item.
  - `jaba_tuning.gd`: the HUD word ids.
  - `jaba_abierta.gd`: the exported kind and look; prompts from the kind; food lying on it turns.
  - `inventory.gd`: each bundle's pace from its kind.
  - `spoilage.gd`: one stack's clock, shared by the inventory and the open structure.
  - `item_data.gd`: `bundle_kind`.
  - `recipe_data.gd`: `dismantle_prompt_id`, which `dismantle.gd` reads.
  - `inventory_strip.gd`: the kind's refusal.
  - `sandbar_island.gd`: salvage leaves the kind's item.
  - `content_validator.gd`: the kind check, the take-down word check and the own-dice check.
  - `spawn_entry_data.gd`: `own_dice`; `poi_placer.gd` lays those rows last, each from its own seed (`island_seeds.gd` `row_seed`, SHA-256).
- **Data:**
  - `resources/nevera_tuning.tres`;
  - `items/nevera.tres` and `items/nevera_cerrada.tres`;
  - `recipes/nevera_abierta.tres`;
  - `scenes/structures/nevera_abierta.tscn`;
  - the HUD words in `hud_text.tres`;
  - a laid-last row on `pois/lancha_turistica.tres`.
- **Art:**
  - `tools/art/fixes/items/nevera.png` and `nevera_cerrada.png`;
  - `tools/art/fixes/structures/nevera_abierta.png`, built into `game/assets/art/`;
  - `item_icons.json` and `structure_sheets.json`;
  - both `License.txt` files of each folder.
- **Tests:**
  - `test_la_nevera.gd`, `_solo.gd` (1 player, offline, through the shell on the mangrove key) and `_net.gd`;
  - the jaba, cajón, salvage and item-source tests kept green; the feathers test's wide late rows may push the cooler, laid after them, as they push the hideout's stash;
  - icon-count re-pins.
- **Docs:** `docs/ITEMS.md`, `docs/ISLANDS.md`, `TASKS.md`.
- **Run bot:** no new rule. It never ties a bundle and never picks up a cooler. The mangrove's island text changes, so runs through the maze look re-roll their load-time dice. Bands are measured paired.
