# Proposal: item-card

## Why

Packing the raft is the decision the whole island leads to, and the HUD hides what it costs. The strip shows an icon, a count and the carried weight; the item line names one verb; the effect line says what the selected use would do for you now. Nothing says what one coco weighs against the 30 you can carry, that the machete in your hand also knocks coconuts down, that the fish will be podrido before the next island, or that the guao burns the hand that takes it. The study's "Item card" row (wave 2: "weight, uses and trade-offs make packing the raft a visible decision") asks for one small card that says it.

## What Changes

- **A card for the selected item.** While the card button is held (`item_card`: **V**, or the left stick's click on a gamepad) and the selected slot holds an item, a dark HUD window (the window kit's `HudPanel`) shows above the notice row, centred, at most 264×108 px. Letting go hides it. A small hint right of the strip, above the weight, names the button ("[V] Ficha") while the selected slot holds something.
- **What it says**, each row built from the item's own data by the rules the run applies:
  - the name and count; the weight of one, of the stack, and the limit ("Peso 0,5 · x3 = 1,5 de 30");
  - the uses left of a tool (orange on its last);
  - its uses with everything they do, uncut and unshortened ("Beber: Sed +15 · Hambre +5 · Energía +10 · Calor -20"), and what a use asks for ("pide con qué abrir el coco"). The first use is wrapped over as many rows as it needs, each other use takes one row; a use made on a teammate is listed only when there is a teammate;
  - what it lets you do (its capabilities: "Sirve pa' abrir el coco, abrir camino") and its verbs as the tool in hand, from `tool_verbs.tres` ("En la mano: tumbar cocos, cosechar más rápido");
  - what it feeds: the fire ("Leña: +90 s de candela") and up to three things it goes into ("Pa' hacer: Fogata, Balsa, Toldo…");
  - the costs, in orange: how long it keeps ("Fresco: quedan 3 min de 15 min", from the `spoil_s` and `spoil_left_s` fields of the `salpreso` change, read by name so the card needs neither), what picking it up does ("Ojo al cogerlo: …") and what its tag draws ("Comida: te la roban los bichos");
  - how many fit a slot, and two rows of the item's own description when there is room.
- **Only what the run does.** Worn slots, passive modifiers and `cooks_into` are item data the simulation does not read yet; the card leaves them out until it does, so it never promises a hat that shades.
- **Words and numbers are data**: `game/resources/item_card_tuning.tres` (size, row limits, the field names read for spoilage, the tag notes, the tool phrases, every word in Spanish and English).
- **`EffectLine.parts`**: the effect line's parts are exposed uncut (the line itself is unchanged), with a `plain` switch that leaves out "(+6 útil)": the card says what the item is worth, the effect line what would land now.

## Solo

The card is one player's own HUD: it opens, reads and closes with exactly 1 player, offline (`test_item_card.gd`). The only rule that involves a teammate is a row: a use made on a teammate ("A otro: …") is listed only while the run has more than one player; solo the row is left out and nothing else changes.

## Calls made without the owner (review after playing)

1. **Hold, not toggle.** The card is up only while the button is down, so it can never be left over the view during a chase. A toggle is one line if the hold tires the hand.
2. **V and the left stick's click.** Every face button, shoulder and D-pad direction is taken; the right stick's click went to another change of this wave (`rest`).
3. **Weights exist**, so the card shows them. It shows the stack against the carry limit, not against "what the raft takes": the raft has no cargo limit of its own today.
4. **Plain amounts.** The card shows "Sed +15", not "(+6 útil)"; the effect line under it still says what would land now.
5. **Spoilage shows the stack's time left** when the slot has it, else the item's whole time. Both field names are in the `.tres`.
