# Tasks

Built on 2026-12-10 in the shared wave checkout. The calls are in proposal.md "Calls made without the owner" and design.md "Decisions".

## 1. Data

- [x] 1.1 `ToolVerb`, `ToolVerbTable`, `game/resources/tool_verbs.tres` (dig, machete on a palm, blade on a harvest). Verified by `test_tool_verbs.gd`.
- [x] 1.2 `BuriedLoot`, `BuriedCacheTable`, `game/resources/buried_caches.tres`. Verified by `test_buried_caches.gd`.
- [x] 1.3 `hud_text.tres`: verbs "Escarbar", "Cavar", "Tumbar coco de", "Sacar"; labels "la arena removida", "la mata". Verified by `test_hud_text.gd`, `test_tool_verbs.gd`.

## 2. The hand

- [x] 2.1 `PlayerBody.held_slot`, `CoopSession.hold_slot` and `request_hold`, `InventoryStrip._hold_selected`. Verified by `test_tool_verbs.gd` (solo), `test_tool_verbs_net.gd` (the host keeps a client's hand, drops a slot that is not there).
- [x] 2.2 `ToolVerbs`, `Interactable.tool_kind`, `tool_verb_for`, `used_verb`, hold, prompt id and wear. Verified by `test_tool_verbs.gd`; unchanged: `test_interaction.gd`, `test_interact_prompt.gd`, `test_hold_ring.gd`.

## 3. Targets

- [x] 3.1 Palm: the machete knocks a coconut down (half the hold, no climb cost, 1 use). Verified by `test_tool_verbs.gd`; `test_palm.gd` unchanged.
- [x] 3.2 Harvest holds: a blade halves them, no wear; a plain pick-up never changes. Verified by `test_tool_verbs.gd`; `test_world_item.gd` unchanged.
- [x] 3.3 Buried caches: cells, drawing, digging by hand and with the shovel-oar, once, contents, the secret cay has none, the island brings its keeper. Verified by `test_buried_caches.gd`.
- [x] 3.4 Host and client: a cache the host opens is open on a client and for a joiner, its things lie on the client's sand, a client cannot open it alone. Verified by `test_tool_verbs_net.gd`.

## 4. HUD

- [x] 4.1 The prompt names the tool's verb and its ring follows the tool's hold (`interact_prompt.gd`). Verified by `test_tool_verbs.gd`, `test_buried_caches.gd`.

## 5. Open

- [ ] 5.1 A source for the shovel-oar (Papo's craft), so the digging row is reachable in a run.
- [ ] 5.2 Read the three roguelikes' dig and search rules once `reference/` is cloned, and record them in design.md.
- [ ] 5.3 `docs/ITEMS.md`: note the built tool verbs beside the tools' "Use" column, and `TASKS.md` (lines handed to the lead).
- [ ] 5.4 A sound cue for digging and for the cache opening (none is played today).
- [ ] 5.5 More kinds from the study: the knife pries nails from a wreck, the machete cuts a mangrove path, the shovel-oar digs a shade pit.
