# Tasks: equipment

Built on 2026-12-12 in its own checkout on top of `todo-aparece`, from the harsh review's finding "passive modifiers and capabilities the run never reads" (handed to this thread) and the `equipment` entry content-batch-4 left in `TASKS.md`.

## 1. Wearing
- [x] 1.1 `InventorySlot.worn` (cleared with the slot, never copied with a moving stack); `Inventory.wear`, `in_effect`, `worn_slot`; `capability_slot` counts only what is in effect
- [x] 1.2 The worn flag in the net entry (trailing `true`), read only for an item with an equip slot; a five-value entry must be freshness plus the flag
- [x] 1.3 `ItemUseData.UseAction.WEAR`; `ItemUser` sends it to `Equipo.toggle`; the WEAR use on the nine wearables with their donning times

## 2. Readers
- [x] 2.1 `Equipo`: `in_effect`, `factor`, `set_value`, `has_capability`, `speed_factor`, `ground`
- [x] 2.2 Heat gain and swim thirst in `PlayerBody._meter_context` (`MeterContext.swim_thirst_factor`, read by `SurvivalRules.thirst_drain`)
- [x] 2.3 Walk and swim speed in the movement step (`_worn_speed_factor`), host and client prediction
- [x] 2.4 Build speed in `Oficio.work_factor` (replaces the keepsake-only read; each item once)
- [x] 2.5 The lure in `CrossingTroll.roll_bites` (`rate_factor`)
- [x] 2.6 The life vest's FLOAT_AT_ZERO_ENERGY in `Crossing._swim`

## 3. The squall and the HUD
- [x] 3.1 `Equipo.blow_off` from the host's `_tick_meters`; `Equipo.at_risk`
- [x] 3.2 `WornWatch` in the run HUD: the warning once per warned weather, the loss line; bubble or notice row; quiet behind a screen
- [x] 3.3 `StripSlot` worn mark; `HudText.slot_use_verb` (Quitarse); `hud_text.tres` verbs and lines
- [x] 3.4 `ItemCardText.gear_parts` and the gear row (dim until worn); `item_card_tuning.tres` words

## 4. Data
- [x] 4.1 Trader offers: Ramón's yarey hat, Mirta's wetsuit, Tito's life vest
- [x] 4.2 `line_spool`: the RIG use (a stick from the shore makes a fishing line, 5 s); `UseAction.RIG` and its verb
- [x] 4.3 Descriptions: the wetsuit drops the coral promise; the pliers work carried
- [x] 4.4 `test_item_sources.gd`: the hat, the vest and the wetsuit leave `WAITS_ON`; the rest name their changes

## 5. Tests
- [x] 5.1 `test_equipment.gd`: wearables and their one use, one per place, leaving the slot, worn-only capabilities, the net entry, every factor, the red-band hat, the squall, the use's verbs, the card's words and rows, the meter context, the pliers' work factor, the vest at sea, the lure's bites, the spool
- [x] 5.2 `test_equipment_solo.gd` (1 player, offline, through the shell): the hat by its use and its mark, the heat, the warned squall and the loss, a hat kept, the fins
- [x] 5.3 `test_equipment_net.gd` (host plus client): a client's fins through the host, its mark and prediction; the host's squall takes a client's hat and the client says so
- [x] 5.4 Re-pinned with dated comments: `test_gear_items.gd` (the wearables' and the spool's uses), `test_item_card.gd` (the gear row; the unfilled-word check reads format codes), `test_salpreso.gd` needed nothing (a malformed five-value entry is still refused)

## 6. Docs
- [x] 6.1 `docs/ITEMS.md` wearables; `TASKS.md` entries

## 7. After
- [ ] 7.1 The belt's two slots (INVENTORY_SLOTS) with the Ex-militar's kit
- [ ] 7.2 Gloves, sandals, sunglasses and the tire with their readers (the oyster cut, the creature counters, the binoculars' glare rule, the sandals recipe)
- [ ] 7.3 The compass, charts and shovel-oar capabilities: the next change
