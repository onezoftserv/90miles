# What is set up does what it says (`lo-armado-cumple`)

## Why

Every card, prompt and line about fires, lamps, traps, structures and gear was read on 2026-12-22 against the code that runs, and each doubtful one was run. Some promised what does not happen: a player set a lamp by their food and the everyday crab took it; put their catch in a tied bundle that "floats" and the king tide deleted it with everything inside; hung a rotten fish that said it was drying in the sun and never would; waited in the hurricane's downpour by a catcher that read "empty until it rains". Others said less than the truth, or a thing that is not in the game (bandages, a patch on the sail).

A card is the only teacher this game has. Where the promise is a good one the game now keeps it; where it is not, the card says what is.

## What changes

The game keeps the promise:

- **Lamps** hold the beach's everyday crab as they hold the red ones: it does not step in, leaves if caught inside, gives up a chase there and takes no food by one. The ship's rats still mind only a fire, as their own rule and card say.
- **The cliff fire** can be lit by hand: a small fire may stand on the cliff.
- **Tied bundles and coolers float**: the king tide and the hurricane's surge leave them where they lie, or buried in the pit they flood.
- **Rain is rain**: a catcher fills in any weather that rains, the hurricane included, and nothing dries in it.
- **The rack** does not take a rotten catch, and says so when what hangs has rotted, on every peer; it is taken down as it is.
- **Red crabs** count for a snare and a net set at night.
- **A ship's room is a roof** to sleep under.
- **The guao** does not burn a worn glove.
- **A flare** with nowhere to land, or one too many, and a lamp set down in the water stay in the hand, and the line says why.
- **A man o' war** stings the bare hand that strikes it, also when that blow kills it.
- **The libreta** says under each thing made on the ground what it is for and what ruins it. Ten descriptions were written for things no bench lists, and nobody could read them; nine are read there now (what the raft takes was already in the list of ways out).

The words change: the cards of the gloves, the oysters, the rag, the torch, the flare, the tarp and the sandals; the recipes of the snare and the rack; the line of a robbed trap; the land crab's and the man o' war's notes and the death tip; the oyster roots' place, which promised that a knife saves the hand; and the king tide's warning, which now speaks of what lies loose.

## Impact

- Specs: creatures-ai, crafting-inventory, weather-daynight, survival-meters, libreta, inventory-hud, content-data (requirements modified).
- Code: `night_thief.gd`, `drift_trap.gd`, `creature.gd`, `tide_keeper.gd`, `hueco.gd`, `rain_catcher.gd`, `tendedero.gd`, `trap_keeper.gd`, `rest_keeper.gd`, `light_keeper.gd`, `item_user.gd`, `inventory_strip.gd`, `pelea.gd`, `recetario.gd`, `libreta_page.gd`; data in items, creatures, recipes and `hud_text.tres`.
- One new synced value: whether what hangs on a rack has rotted.
- One player offline gets all of it; nothing asks for a second.
