# Design: la-pala

## Shape

- **`Hueco`** (`game/scenes/structures/hueco.gd`, scene `hueco.tscn`) is the structure the ground recipe `hueco` spawns. `SitePlacer.make_structure` loads it, `attach_sync` adds its synchronizer, and the session's spawner gives it to every peer, a late joiner included.
  - It owns a `FoodPoint` at priority 2, the same as the pot, the sticks and the bundle. `point_prompt` returns `pit_put`, `pit_take` or nothing, and `prompt_target` names the stack in hand, or the first buried stack plus how many more ("Coco +2").
  - A press reaches `_on_interacted` on the host. The host runs `bury` or `dig_out`, chosen by the same `point_prompt` every peer's HUD reads.
- **Contents.**
  - The host holds the buried stacks in an `Inventory` child (`contents`) with `pit_stacks` slots and no weight limit.
  - `buried` is the comma-joined item ids in order. It is the one synced property (`SitePlacer.state_sync`), and it drives the prompt and the look on every peer.
  - The room check reads `buried`, so a client knows when the pit is full.
  - The host steps `contents.spoil` in `_physics_process`, so food turns as it does when carried.
- **Shade.**
  - The pit's `_ready` calls `GridTerrain.shade_by_structure(cell, true)` on the session's terrain, and `_exit_tree` calls it with `false`. A refcount per cell, `structure_shade`, means two shades on one cell undo cleanly.
  - Every peer runs this on its own pit, so every peer's terrain has the shade. The client's prediction and the host's simulation agree on hiding.
  - `GridTerrain.is_shaded` is the layout's `shaded` or `structure_shade`. The new `is_roofed` is the layout's `shaded` alone.
- **Who reads which.**
  - *Shade (`is_shaded`):* the sun's meter rules (`MeterContext.shaded`, so heat falls and the thirst factor is off), the siesta (`RestKeeper.refusal_for`) and hiding on land (`MovementModel.step`'s `roofed` argument, `HiddenRules.is_hidden_on_land`).
  - *Roof (`is_roofed`):* the rain (`MeterContext.open_to_rain`, which `PlayerBody` sets when a cell is shaded but not roofed, read by `SoakTuning.rate`), the squall overlay's shelter, the patrol's smoke rule, the terrain view's shade decals and the tide band's cave test.
- **Ground craft verb.** A ground recipe may name its prompt verb in `RecipeData.ground_prompt_id`. `GroundCraft.prompt_id_for` returns it for the player the point belongs to; every other recipe keeps `ground_craft` ("Armar").
- **Drawing.** `PropLook.draw` with `structures/hueco_frames.tres`: "open" while nothing is buried, "stash" once something is. The pit lies flat at `DecorView.FLAT_Z`, over the terrain decals and under every actor.

## Decisions

1. **One pit does three things.** Shade, cover and a stash are all "a hole in the sand". One structure keeps the recipe list and the prompts short, and the shovel's two capabilities each get a reader: DIG stays the buried-cache verb, BURY_STASH gates the pit.
2. **Shade, not a roof.** A pit keeps the sun off and hides a body from a boat's light, but rain falls into it and a fire's smoke rises out of it. So the rain still soaks you there, and the patrol's smoke rule ("not on a roofed cell") stays the rule as written.
3. **No terrain change.** The grid is shared data that the layout writer, the tide, the generator's checks and the art all read. A count of structure shade on the side of the grid undoes itself when the pit goes and touches none of them. The terrain view never draws it, because the pit draws itself.
4. **Four stacks, whole stacks.** A press buries the whole stack in hand, and a press with an empty hand digs everything out: the locker's and the bundle's one-press rules. Four is less than a raft locker, so the pit is a cache, not storage. A sealed bundle goes in whole, and that is how to bury more.
5. **Keepsakes never go in.** A keepsake belongs on the player (between-runs) and the secret's items on the secret's path. The pit refuses what a bundle refuses (`Jaba.tuning().refused_tags`), so that rule lives in one place.
6. **Food keeps turning.** A pit in the sand is not a cooler. Buried food spoils at the carried pace, so the pit is for tools and spare materials, and for food that keeps.
7. **Nobody's to lose.** Thieves take pick-ups only (`NightThief`, `SwoopSteal`), so a pit is safe from crabs and gulls, which matches "Stashes" ("a buried bag is safe"). A captive's confiscation empties the player's bags, not the pit. What is buried stays on the island when the party sails, like every structure.
8. **Where it can go.** Sand and soil (beach, dune, scrub, hammock, casuarina), never rock, shingle or water. Ground craft's 1.5-tile spacing keeps a fogatica out of a pit, and keeps a pit clear of any build site or structure. A fire that does end up on a pit's cell still smokes (decision 2).
9. **Its cost.** 8 s, 5 energy and one use of the shovel's 30. Digging is real work, but a midday pit is worth it on a reef with no shade.
10. **The hurricane dig-in waits.** The shovel's description no longer promises it. It belongs with the storm's own change.

## Reference games

Read in `reference/` and `docs/REFERENCE_DST.md`. Ideas only, with no code, data, names or text taken from any game.

- **Don't Starve Together**
  - *Shovel* (wiki page "Shovel"): the shovel digs up what grows or lies in the ground and does not build. Borrowed: the shovel is the tool that opens the ground. Rejected: digging up plants and graves, because our DIG already has its job (the buried caches).
  - *Siesta Lean-to* (wiki page "Siesta Lean-to"): a daytime rest in the shade that restores at a cost in hunger. Borrowed through our own siesta, which already needs shade: the pit is shade you can make anywhere on sand.
  - *Overheating* (wiki page "Overheating"): shade and cover slow the heat but do not stop summer. Our heat already falls in shade. The pit adds no cooling of its own and only gives the shade.
  - *Backpack/DST* (wiki page "Backpack/DST", and our note in `docs/REFERENCE_DST.md` "Backpacks"): "a dropped pack is a stash; a tied or buried one is safe." Borrowed: a buried stash that thieves cannot reach.
- **Shattered Pixel Dungeon** (`levels/features/HighGrass.java`, `HighGrass.trample`): tall grass hides whoever stands in it from sight, and trampling wears it down to plain grass. Borrowed: a cell that hides you from far-off eyes. Rejected: wear on the cell, because a pit does not fill in by being stood in.
- **Brogue CE** (`src/brogue/Items.c`, `tunnelize`): the tunneling bolt turns wall cells into floor, a terrain change made by an effect. Rejected for the pit: our pit changes no terrain (decision 3).
- **DCSS** (`stash.cc`, `stash.h`, the `Stash` and `StashTracker` classes): there, a stash means the item piles the player has seen, tracked for search. It is a memory, not a hiding place, so there is nothing to borrow.

## Risks

- A pit hides a standing player from the patrol's light. On a reef with sand that makes hiding easier, but it costs a shovel use, 5 energy and 8 s, and it hides only the pit's one cell.
- Burying the shovel itself is allowed: with the shovel in hand, the next press on the pit buries it. The prompt names it ("Enterrar: Remo pala"), and a press with an empty hand brings it back.
- What is buried is left behind when the party sails. That is the point of a cache, but a player may forget it. The pit's "stash" look shows something is still in it.
- The run bot never digs, so `test_run_bot.gd` is unchanged.
