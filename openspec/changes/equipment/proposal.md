# Proposal: equipment

## Why

The harsh review of main 8edb713 (project memory `harsh-review-2026-12-12`) handed this thread its finding "passive modifiers and capabilities the run never reads". Items carry `equip_slot`, `modifiers` and `capabilities`, and their descriptions promise what those fields say, but before this change nothing read `equip_slot`, and `ItemData.modifiers` were read only for keepsakes:

- the yarey hat says it keeps the sun off and a squall blows it away: neither happens, and nobody can find one;
- the fins say you fly in the water and waddle on land; the life vest says it keeps you afloat with no energy; the wetsuit says swimming makes you less thirsty: none of it runs;
- the pliers say you build faster with them; the lure says fish bite twice as often: nothing reads either;
- `Inventory.capability_slot` counts any carried item, so a pair of gloves in the bag would protect your hands;
- Mirta sells a spool of nylon that does nothing at all.

`TASKS.md` has carried the `equipment` change since content-batch-4 (2026-11-14), and the secret cay's red-band hat has waited on "the first equipment change" since then.

## What Changes

- **Wearing.** An item with an equip slot gets one use, Ponerse ("Put on"), which spends nothing and takes the item's donning time from data (0.5 s for a hat, 3 s for the wetsuit). Pressed again on a worn item the same use reads Quitarse ("Take off"). A worn item stays in its strip slot, which shows a small green mark. One item per body place: putting on a second item for the same place takes the first off (fins and sandals share the feet). A stack that leaves its slot (dropped, given, put in a bundle) comes off.
- **What counts.** An item with an equip slot works only while worn; an item with no equip slot works while carried (the pliers, the lure, keepsakes). Each item id counts once. `Inventory.capability_slot` skips a slotted item that is not worn.
- **Readers** for the modifiers and capabilities that items carry:
  - heat gain (the hats ×0.7, at sea too; the wetsuit ×1.2 on land) in the meter context;
  - walk and swim speed (the fins ×1.3 in the water and ×0.7 on land, the life vest ×0.8 in the water) in the movement step, on the host and in a client's prediction;
  - swim thirst (the wetsuit's 2 instead of the tuning's 3) in the thirst drain;
  - build speed (the pliers ×1.5, multiplying the background, the almendrón key and a song) in the work factor;
  - the line-fishing rate (the lure ×2): the stern line's bites at the launch are multiplied by the best rate among the living riders;
  - FLOAT_AT_ZERO_ENERGY (the life vest worn): a rider with no energy left at sea does not drown.
- **The squall takes a worn hat.** When a squall falls, the host removes every worn item whose `drops_in_weather_ids` names it (the yarey hat goes into the sea; a hat in the bag stays). When the squall is warned, a player wearing such an item says so once ("Viene el turbión: o me quito el sombrero de yarey o se lo lleva el viento."), and when it is taken they say that too, in a bubble only they see or on the notice row.
- **The card says what gear does**: a row led by "Puesto:" (dim until the item is worn) or "Encima:" lists each modifier in words ("calor -30%", "nadar +30%", "sed al nadar -33%") and "el turbión se lo lleva". The rule that the card hides worn slots and modifiers is lifted; cooking stays off the card.
- **Sources, data only.** Ramón sells the yarey hat (value 3), Mirta the wetsuit (5), Tito the life vest (6); the fins already lie in the tide cave. Mirta's spool gets a use: Armar ("Rig"), with a stick from the shore in the bag, winds it into a new hand line (5 s).
- Descriptions that promised what does not run are trimmed (the wetsuit's coral cuts; the pliers work carried, not only in hand).

## Solo

Everything works for one offline player: wearing is a use on the player's own item, every reader reads the player's own body, the squall and its lines need no teammate, the lure counts the lone rider, and the sources are traders and a cave one player can reach. `test_equipment_solo.gd` (1 player, offline, through the shell): the hat goes on by its use and the strip marks it, the sun's heat drops by 30%, a warned squall is said, the falling squall takes the worn hat and leaves the one in the bag, a hat taken off in time is kept, and fins slow the walk only once on.

## Out of scope

- The military belt's two extra slots (INVENTORY_SLOTS): the strip, the weight row and the net state all assume a fixed slot count; it waits with the Ex-militar's starting kit (content-batch-9).
- Gloves, sandals, sunglasses and the tire stay on `test_item_sources.gd`'s waits-on list: the oyster cut, the creature counters that read worn sandals, the binoculars' glare rule and the sandals recipe are other changes.
- Coral cuts (the wetsuit's CORAL_DAMAGE): no coral harms anyone yet.
- The compass, the charts and the shovel-oar's capabilities: the next change.
