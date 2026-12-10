# Design: item-card

## Context

`InventoryStrip` (`game/scenes/ui/inventory_strip.gd`) owns the selected slot, the item line and, through `HudNotice`, the effect line. `EffectLine` already turns a use's effects into words by the rules the host applies. `ItemData` carries weight, uses, capabilities, tags, pickup effects and (since `salpreso`) `spoil_s`; `ToolVerbTable` says what a tool in hand does. The card is a second reader of the same data.

## Decisions

1. **Three small pieces.** `ItemCardText` (`game/scripts/ui/item_card_text.gd`) is pure: an item, its slot, the holder and the tuning in, rows with a tone (title, plain, warning, dim) out. `ItemCard` (`game/scenes/ui/item_card.gd`) is a `Control` that lays the rows out on a `HudPanel` window. `InventoryStrip` holds the button, decides when it shows and caches the recipe names. Nothing else knows about the card.
2. **Where it sits.** Centred, its bottom edge at y 304, two pixels above the notice row (306 to 316), growing upward by 10 px a row to at most 10 rows (top at 196). The meters window is the top-left corner and the clock the top band, so a card of any height reaches neither; a test checks the tallest card against the meters, the clock, the notice row, the item line and the slots. Its panel carries the `HudPanel` variation, so `RunHud.panel_rects` already counts it and the interact prompt keeps clear of it like any window.
3. **Row width is glyphs.** 264 px less 4 px of padding each side is 32 glyphs of the 8 px font. `wrap_parts` never splits a part ("Hambre +5" stays whole); a part longer than a row is cut with "…". Rows after the first of a wrapped group are indented two glyphs.
4. **Order is priority.** Name, weight, uses left, uses, what it is good for, in hand, fuel, then the costs (spoilage, pickup, tags), then recipes, stack size and description. Rows past `max_rows` are dropped from the end, so the description goes first and a cost never does.
5. **Built when something changes.** The strip polls the button every frame but rebuilds the rows only when what they read changes (the slot, its item, count, uses and freshness to the 10 s, the locale, the limit, the meters to the point); `card_builds` lets a test pin that.
6. **Defensive reads.** `spoil_seconds` and `spoil_left` read the field names in `ItemCardTuning.spoil_fields` and `spoil_left_fields` with `in` and `get`, so the card compiles and runs with or without the `salpreso` change and with a renamed field after a data edit.
7. **Only real rules.** A row exists only for data the simulation acts on today. Checked while writing: item `modifiers`, `equip_slot`, `cooks_into` and `blood_scent_when_carried` are read by no script outside the data classes, and of the tags only FOOD is acted on (`CreatureWorld.is_food`). `tag_notes` is data, so a note for SHINY or MEAT is one line when a creature reads them.
8. **Input.** A new action `item_card` in `project.godot`. `test_input_map_hud.gd` already fails if two actions share a key or button. The hint takes its label from `InputLabels`, so it follows the last device.
9. **No simulation.** The card reads the local inventory copy and writes nothing; no RPC, no synced property.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources for this change. No code, data table, number or text is copied from any game.

- **Don't Starve Together**: the project's DST study lists this idea as "Item card" (its HUD table: weight, uses, fuel, slot and trade-offs read from the item's data) and points at the game's hover text over an item. No wiki page describes that widget, and none was read for it; `docs/REFERENCE_DST.md` has no entry. Borrowed: one place that states an item's facts before you commit to it. Our twist: the card is about carrying (weight against a limit, freshness, what it goes into), because our decision is what to load, where DST's hover text is about what a click will do. Rejected: a card that follows the pointer (we have no pointer on a gamepad; ours belongs to the selected slot) and always-on text (it would sit over the play view).
  - *Spoilage* page (as summarised in `docs/REFERENCE_DST.md`): freshness shown on the item. Borrowed for the freshness row only; the rule itself is the `salpreso` change's.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: sources not read here. The strip's existing comments record two ideas already taken from them (SPD's `ItemSlot` warning on a last use, which the card repeats as its orange "uses left" row; Brogue's "food check" that the effect line's "(+6 útil)" follows). How each of the three lays out its item description screen is an open reading task (tasks.md 4.2).

## Risks

- Ten rows of 8 px text is a lot to read in real time. The hold makes it a deliberate look; the order puts the two packing facts (weight, freshness) where the eye lands.
- The tool phrases for target kinds (`tool_kind_words`) are a second place a new tool verb's words live; a kind with no phrase falls back to its prompt verb, so a new row never shows nothing.
