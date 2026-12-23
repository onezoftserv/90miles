## Why

A player decides what to eat from three things: the item's card, the row over the bag, and what the row over the pot or a companion says. A review of every food, drink and medicine against the code found places where one of them promises what the run does not do. The worst cost a life: the noni says it "quita el veneno", and it did nothing against the manchineel, the one poison that kills. Others waste an item (a second milordo for an Ánimo that comes once a day), hide a risk (the mushroom's visions, a second swig of rum) or send the player the wrong way (the tip for the thirsty said to fill the bag, and at sea nothing in the bag is drunk).

## What Changes

- **Poison is one thing.** What the manchineel and the lionfish do over time is the poison status while it runs: "Envenenao" with its time on every screen, and the noni ends all of it.
- **The row and the card say what a use does now.** A rolled gain reads as a chance ("A veces Salud +30"), the visions are said, and so are the rum's two swigs in a row; a gain already had today is left out until tomorrow; what an oficio is spared is judged on whoever it lands on.
- **The card of food that has turned** says so in its title, tells what eating it gives now and drops the fresh food's clock.
- **A can asks for what opens it everywhere**: in the hand, over the pot and for a companion, who now eats it. Without the tool, the row says "Te falta con qué abrir la lata.".
- **Companions' flasks** take boiled water and the water pouch, as a cup of rain.
- **Companions' refusals are true**: the red tide has its own line, and no line blames food that is just turning.
- **The suero cools** the teammate it is given to, as it cools whoever drinks it.
- **Words**: the can, the rum, the mushroom and its bait, the aloe, the coconut, the mango, the sugar, the well's cup and the tip for the thirsty, in both languages.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `survival-meters`: a poison over time is the poison status, and a cure ends it.
- `crafting-inventory`: what opens a can; a drink given is the drink taken; a limit's gains reach every peer; a used-up gain is nothing to do.
- `inventory-hud`: chances, visions and used-up gains on the effect line; turned food's card; an item's words are true.
- `npcs-dialogue`: more waters for a flask, the can for a companion, true refusals.

## Impact

- Code: `survival_meters.gd`, `effect_applier.gd`, `use_outcome.gd`, `item_user.gd`, `effect_line.gd`, `item_card_text.gd`, `inventory_strip.gd`, `interact_prompt.gd`, `caldero.gd`, `companion.gd`, `companion_keeper.gd`, `companion_vitals.gd`, `run_snapshot.gd`; one more synced property on the player (`gains_taken`).
- Data: nine items, the lionfish, ten companions and their talks, the death tips, `hud_text.tres`, `item_card_tuning.tres`.
- No number of difficulty changes. Five things weigh a little on balance and are named in `design.md`.
