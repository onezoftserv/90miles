# Proposal: a-la-brasa

## Why

Raw fish, raw crab, raw hutía and turtle eggs each name the cooked item they become at a fire and how long it takes (`cooks_into`, `cook_time_s`), and the requirement "Raw food names its cooked form" says so. Nothing read those two fields: the only fire cooking in the game was the pot, which needs a can eaten first and turns two or three pieces into a dish. So:

- a player with one fish and a fire had no way to make it safe; eating it raw is a 30 % poison roll (20 health over 30 s), the crab's too, the eggs' an upset stomach;
- `fish_cooked`, `crab_cooked` and `turtle_eggs_cooked` had no source at all. `test_item_sources.gd` (todo-aparece) carried them on its waits-on list under `item-effects-runtime`, and `hutia_cooked` came only from the snare's catch;
- the fire's use beyond morale and light at night was the pot alone.

`docs/REFERENCE_DST.md` ("Cooking on a fire") already suggested the borrow: quick per-item cooking at any lit fire that removes the raw poison roll and halves the spoilage built up, which works solo and gives the fire a use. `TASKS.md` lists "cooking at a lit fire from `cooks_into` and `cook_time_s`" under `item-effects-runtime`; this change takes that part.

## What Changes

- **Sticks over every fire.** Every island fire, the bench's fire and a fogatica alike, gets sticks (`Asador`, a child of the fire made the way the pot is). A player with something that roasts in hand (an item with `cooks_into`) stands at a lit fire and the prompt reads "Asar: Pescado crudo"; a press puts as many of that stack on the sticks as fit, up to the tuning's 3, all of one kind.
- **Roasting takes the item's own time** (`cook_time_s`: fish and crab 20 s, hutía 25 s, turtle eggs 15 s) while the fire burns. A dead fire roasts nothing and a relit one goes on. Putting more on starts the roast over for all of it.
- **Taking them off.** With an empty hand, or with other food that roasts in hand, a press takes what is on the sticks: roasted once done ("Quitar del fuego: Pescado asado"), raw before. What does not fit in the bags stays on the sticks. With wood or a tool in hand the sticks offer nothing, so the fire's own prompts answer (feed it, put it out), as with the pot.
- **Freshness.** A raw piece keeps spoiling on the sticks until it is roasted. A roasted piece comes off with half the spoilage the raw one had built up undone (`fish_cooked` keeps 1800 s, so a fish half gone comes off three quarters fresh). A rotten piece comes off rotten.
- **The pot and the sticks never share a fire.** With the pot on a fire the sticks offer nothing; with anything on the sticks the pot cannot be set.
- **A fogatica that leaves nothing** drops what was on its sticks where it stood, as it was.
- **Every peer sees the sticks.** What is on them, how many and whether it is roasted reach every client and a late joiner through a second synchronizer on the fire (as the pot's); the pieces are drawn over the fire with their own icons on a stick.
- **Item sources.** `fish_cooked`, `crab_cooked` and `turtle_eggs_cooked` leave the waits-on list of `test_item_sources.gd`: anything whose raw form is reachable is reachable roasted wherever a fire can be built.

## Capabilities

### Modified Capabilities
- `crafting-inventory`: new requirement "Roasting at a fire"; "The pot" gains that it is set only on a fire whose sticks are bare.

## Impact

- New `game/scenes/structures/asador.gd`; `fire.gd` makes the sticks, adds their synchronizer and spills them; `caldero.gd` refuses to be set over busy sticks; `CraftingTuning.roast_slots`; two HUD prompt verbs.
- Tests: `test_a_la_brasa.gd`, `test_a_la_brasa_solo.gd` (1 player, offline, on the sandbar with the HUD), `test_a_la_brasa_net.gd`; `test_item_sources.gd` learns that a fire roasts.
- No new item, art file, autoload or network message. Solo: one offline player roasts alone; nothing in the rule needs a teammate.
