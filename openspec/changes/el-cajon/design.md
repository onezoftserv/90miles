# Design: el-cajon

## Shape

- `RaftLocker` (`scenes/structures/raft_locker.gd`) is the raft's child `Cajon`, at the same path on every peer. It holds an `Inventory` with no weight limit and the fitting's slot count. It has an `Interactable` with the prompt `cajon_open` ("Abrir el cajón 2/6"). The host's `put_from`, `take_to`, `unload` and `load_stacks` move whole stacks, with their uses, freshness and bundle. `advance` spoils the stacks and sends them to the clients when they change. A forced push follows every move.
- `RaftStove` (`scenes/structures/raft_stove.gd`) is the raft's child `Fogon`. It has a `FoodPoint` that lights it, `lit` and `burn_left_s`, and a `Caldero` attached to it. `Caldero.fire_lit()` reads the parent's `lit`, so the pot needs no change. The host sends `[lit, mounted, stew, spoiled]` when they change.
- `Raft._fit_base()` creates or removes both nodes from the fittings: `VesselFittings.set_value(VESSEL_LOCKER_SLOTS)` (new) and `has_flag(VESSEL_STOVE)`. It runs on `finish_job`, `refit`, `receive_state` and any change seen in `_process`. `Raft.send_state_to` sends the locker and stove after the fittings, so a joiner's nodes exist before their RPCs land.
- Crossing. `SandbarIsland._on_route_started` calls `Raft.unload_for_crossing()`, which spills the pot and returns the stacks, and the host stows them in `IslandTravel` by route (`stow_cargo`). `IslandTravel` spoils them each physics frame. On `_load` the host calls `_take_cargo()`, which takes the sturdiest intact raft's route (`_beached_result`) and clears every hold. If the raft came ashore, `SandbarIsland.restock_raft` loads them. Otherwise they are lost. The crossing node and its snapshot are untouched: the cargo never needs to reach a client at sea.
- UI. `CajonPanel extends HudHoldPanel`, the window kit the trade and domino panels already use. Grep found no chest or stash transfer UI: the jaba and the rack take the stack in hand through a `FoodPoint`, and that cannot choose which stack to take out. `InteractPrompt.cajon_pressed` opens the panel on the pressing peer, as `raft_pressed` opens the raft's list. `RunHud` owns one panel.
- Net. `CoopSession.request_cajon_put(path, slot)` and `request_cajon_take(path, index)` are `@rpc("any_peer", "call_local", "reliable")`. The host checks `_acting_body` (alive, standing, not captive, rate limited), that the locker is in this session, and reach (`HOLD_REACH_PX`). The client sends its own slot index. The host reads its own copy of that inventory, so a forged index only moves the sender's own items.

## Decisions

1. **Recipes.** The cajón costs 3 driftwood and 1 rope. Both are common or craftable (`rope_twist`), so the first base piece is in reach on island 1 or 2. Nails are scarce (coast cay, caches, traders) and stay for the clavazón. The fogón costs 1 caldero and 1 rope. The empty tin is what a can of carne rusa leaves (`canned_food.remainder_item_id`). Spending one on a stove means a second can is needed for the pot. That is a real choice, and each lighting then saves the fogatica's 2 driftwood and its placement.
2. **Size is data.** The slot count is the fitting's modifier value (6), so a bigger locker is a new `.tres`. Six is between the jaba's 4 stacks and a player's slots: enough for a stash, not a second bag.
3. **Food keeps turning** at the carried pace. Bundles turn at the jaba's `spoil_factor` (`Inventory.spoil`). That holds beached and at sea, so the locker is no fridge, like the bundle (`test_jaba_amarra.gd`).
4. **Not a lit fire.** The stove raises smoke (patrols watch smoke) but does not join `lit_fires`. Company at night, light, creature fear, raids and the smoulder all read that group, and a tin can on the sand should not change them. Keeping it out also keeps this change away from the creature files another worker owns.
5. **Lighting** costs 1 driftwood and 1 tinder, a 1 s hold and 240 s of burn, all in `raft_base_tuning.tres`. That is cheaper than the fogatica (2 driftwood, 150 s) because the tin keeps the heat. When it burns out, the pot stays on and offers its contents back, as on a fire that went out.
6. **Lost with the raft.** A broken crossing, or an arrival that wears the raft to 0, beaches nothing, and the hold is cleared. The recipe description and the panel's warning line say so.
7. **Cap 8 to 10.** The two new fittings make nine. `VesselFittings.MAX` and `Raft.MAX_FITTINGS` go to 10. A test checks that every shipped fitting fits.

## Reference games

`reference/` is not cloned in this checkout, so the three roguelikes are cited by file and function from memory, for ideas only. DST is read through the wiki and `docs/REFERENCE_DST.md`.

- **Don't Starve Together.** Wiki pages *Chest*, *Boat*, *Crock Pot*, *Fire Pit*. Borrowed: a box built on a boat, which DST lets you place on the deck, stays with the boat wherever it sails, and *Boat* says everything built on a sinking boat is lost. Borrowed: cooking is a station you build (the Crock Pot on any ground or deck), apart from the fire's light and warmth. Rejected: a container that slows spoiling (DST's *Ice Box*). In our cajón food turns as it does in the hand, because salt and drying are our preservation (`salpreso`). Rejected: DST's per-slot item grid UI. Our window kit is text rows.
- **Shattered Pixel Dungeon.** `items/bags/Bag.java` (`collect`, capacity by type) and the hero's `Belongings`. Borrowed: a container that is an inventory of its own with a fixed slot count. Rejected: bags inside the hero's pack. Ours is a fixed place, not something carried.
- **Brogue CE.** `src/brogue/Items.c`: no storage outside the pack, and items left on a level stay there. That is the "abandoned island" problem the review names, which we reject.
- **DCSS.** `crawl-ref/source/stash.cc` (stash tracker). Rejected: DCSS remembers stashes per level and never moves them. Our point is that the stash moves with you.

## Risks

- The locker point is one tile beside the work point. On a raft site with water on both sides of that line it may stand in shallows. Players wade there, and the launch and work points are unchanged.
- The cargo is host-only at sea. If the host leaves mid-crossing, the run ends anyway (host-lost screen).
