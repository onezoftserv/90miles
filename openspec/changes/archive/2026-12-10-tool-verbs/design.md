# Design: tool-verbs

## Shape

- `ToolVerb` and `ToolVerbTable` (`game/scripts/interaction/`, data in `game/resources/tool_verbs.tres`): the rows and the first-fit lookup by target kind and the item's capabilities.
- `ToolVerbs` (static, pure): the item in a player's hand (`held_slot`, read by name so `Interactable` never loads `PlayerBody`), the verb for a kind, the hold with a verb, and the wear.
- `Interactable` gains `tool_kind` and `used_verb`. `hold_time_for`, `prompt_id_for` and `use` ask `ToolVerbs`, so the host's `InteractionHold`, the HUD's `PressTimer` and the prompt all follow the tool with no change of their own. `use` tells listeners which verb was used (`used_verb`, set only while `interacted` is emitted), then wears the tool on the host.
- `PlayerBody.held_slot` (-1: nothing), `CoopSession.hold_slot` and `request_hold` (host: range check, then set), `InventoryStrip._hold_selected` (each frame the strip shows: if the body's hand is not the selection, set it and tell the host; a new body after a rejoin is told again).
- `BuriedCache` (an `Interactable` that draws itself: turned sand and two sticks, then an open hole), `BuriedCaches` (the island's keeper: cells, digging on the host, the open state for clients and joiners), `BuriedCacheTable` and `BuriedLoot` (data in `game/resources/buried_caches.tres`). `SandbarIsland.furnish` calls `BuriedCaches.furnish` once; the generator is untouched.
- `Palm` skips the climb cost when the hold was done with a tool verb. `palm.tscn` and `world_item.tscn` name their kinds.

## Decisions

1. **Capabilities are the verb ids.** `ItemData.capabilities` already says what an item can do and recipes already ask for capabilities, not ids. A second "verb id" field on items would duplicate it.
2. **Rows live in one table, not on each target.** Targets name a kind; the table says what each tool does to that kind. A scene's interactable needs one line, and all the numbers sit in one file.
3. **Absolute or scaled holds.** A different job has its own time (digging: 1.5 s); a quicker version of the same job is a share of the target's own hold, so each harvest keeps its tuned length. A scaling row does nothing on a target with no hold, so a plain pick-up never changes verb.
4. **The prompt and the host share the rule.** Both call `Interactable.prompt_id_for` and `hold_time_for` with the body, so a client's ring ends when the host's hold does, as long as the host has heard the selection. A press within a few milliseconds of a slot change can be timed with the old tool on the host; the host's result stands.
5. **The cache's contents are the host's and fixed.** `contents(index)` is a seeded roll from the island's seed and the cache's index: the same whoever digs, whenever, and reproducible in tests.
6. **Bare hands pay energy, a tool pays a use.** The same trade as the fogatica's friction against a lighter (`fire-anywhere` decision 6).
7. **Drawn, not sprited.** The cache is a few rectangles and two lines in the kit's sand and wood colours, under the players (`z_index` -1). It changes nothing in the simulation.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from the project's own study document and `docs/REFERENCE_DST.md`. No code, data table, number or text is copied from any game.

- **Don't Starve Together** (wiki pages, in our own words):
  - *Tools* and the pages of single tools such as *Shovel* and *Axe*: which action a target offers depends on the tool the player has ready, and each action costs the tool a use. Borrowed: the tool in hand picks the verb, and a different job wears the tool. Changed: our "in hand" is the selected strip slot, not an equip slot (`docs/REFERENCE_DST.md` rejects a hand slot), and with no fitting tool the target keeps a bare-hands verb, so solo is never locked out. Rejected: targets that cannot be worked at all without the tool.
  - *Shovel*: digging things out of the ground is the shovel's job. Borrowed as the cache's fast verb. The marker (turned sand and crossed sticks) and the contents table are ours.
  - The study also names the files it read the idea from (`components/workable.lua`, `componentactions.lua`); they were not opened here.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: the project documents record a searchable hidden-thing idea for these (secret doors and buried items found by searching); nothing was read from their sources here. Borrowed nothing beyond "a readable sign marks the spot", which the brief asks for. Checking their dig and search rules is an open task (tasks.md 5.2).

## Risks

- The knife starts in the first slot, so most players get the quicker harvest without choosing it. That is why the speed-up costs nothing.
- A cache can give a rope, which the raft needs. About 3 islands in 10 give a rope this way (a cache on 6 in 10, and a rope in a little under half of them); the run bot never digs, and its runs are unchanged.
- `Selection is not holding` was a deliberate earlier decision; this narrows it. If it reads badly in play, the table can be emptied and everything returns to today's behaviour.
