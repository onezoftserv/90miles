# Design: la-pesca-del-bot

## Context

- `HandWork` (`scripts/crafting/hand_work.gd`, la-pesquera) decides what the item in a player's hand does where they stand: `SPEAR` in `FoodTuning.spear_terrain` (shallows, brackish, reef flat; 3 s, 2 energy and one use a strike, 0.35 a fish), `LINE` with deep water within `line_reach_tiles` (2) (8 s, no energy, 0.5 a fish, one use a fish). `hold_time_for` gives the hold, `work` does it on the host; a fish that does not fit is lost with the use.
- `Asador` (`scenes/structures/asador.gd`, a-la-brasa) is the sticks on every fire: `put_from` takes the held stack (up to 3, one kind), `advance` roasts it in the item's `cook_time_s` while the fire burns, `take` gives the roasted form. The sticks step in their own `_physics_process`, which the bot's paused tree never runs; the pot and the sticks never share a fire.
- The bot already lights a fogatica to distil (`_distil`, `_light_here`), keeps a still, and acts on a host's objects by direct calls (`Caldero.distil`, `Well.use`) rather than the interaction picker.
- Raw fish and crab carry a 30 % poison roll (20 health over 30 s), which `_use_gain` does not read as harm, so the bot ate them raw like any food.
- A lit fire is smoke: a patrol boat that watches for smoke raises an alert on it (`PatrolRoute._watch_smoke`) and a squad landing heads for it (`_beach`).

## Decisions

### D1. Fish only for food it lacks
Fishing is a food source behind every other: in `_choose` the hunger branch fishes only after `_feed` found nothing carried, lying or on a palm. A need ends at the first fish (one fish lifts a careful bot from under 40 to about 70), so the bot eats and goes back to its errands. Rejected: fishing to top up hunger, which made the bot stand at the water while the raft waited.

### D2. Spares only while the launch waits
The careful bot carries spare food for the crossing. Fishing for spares happens only when the raft is ready and the launch cannot go now (`_launch_ready` false: a lookout sees the raft, a squall is about), checked from `_stock` and from the launch's own 3-second needs check, and it ends the moment the launch can go. It never starts once the norte's first line has come (`sky.norte` ≥ 1), when the careful player is in a hurry. This keeps the stay as long as it was: fishing fills a wait that was already there.

### D3. A budget per island
150 s of fishing at most on an island, and none after 60 s without a fish (seven line holds; under 1 % of line waits go that long). Thirst with a drink in reach ends any fishing first; raids, patrol lights and soldiers clear every task as before. A cell where the hand does nothing (the tide moved the water) is not tried again on that island. A full bag does not fish, because the game loses a fish that does not fit together with the line's use.

### D4. Where to stand
The nearest cell by walking, counting the current terrain (the tide band changes): for the line dry ground with deep water within the tuning's reach (the bot does not wade to fish with a line); for the spear a spear terrain, reef flat or shallows, and only with 10 energy in hand. Never within 2.5 tiles of a creature that stings or pinches (urchin fields, men o' war, crabs) or of another body's fishing spot.

### D5. The tool
The careful bot picks up a line or a spear lying where it knows, else makes a spear at the island's bench (the sandbar and the coast cay have one) with its knife and one driftwood, but only one the raft does not want (a mend kit's two, or what its site still needs). A line is preferred to a spear when both are carried and a spot exists: it costs no energy. The rusher fishes only with a tool it already has.

### D6. Roast before eating raw
When the food `_feed` would eat roasts (`cooks_into`), the bot first looks for a burning fire within 20 tiles whose sticks it can use (bare, or holding its pieces) and goes there: an empty pot on the fire comes back to the bag, the raw stack goes on (`Asador.put_from`, the held slot set as a player would), the roast is waited out (a stick on the fire when it burns low and wood is spare), and the roasted pieces come off (`Asador.take`) and are eaten next. Pieces left on sticks by an interruption are seen to later (any fire with pieces counts). A player who roasts ranks raw food at half its gain, so roasted food and any other food go first.

### D7. Light a fire to roast only with fuel to spare and no boat near
The careful bot lights a fogatica just to roast only for a need (hunger under its eat threshold or energy under its own, with raw food), never for the careful top-up before a launch (a first measure did, and on seed 8 the 40 s let a raid catch the launch); a top-up does not eat raw food a fire could roast later. It lights one only when the island has two driftwood beyond what the raft wants (carried or lying where it knows; it picks them and tinder up), and not while a patrol's light is near. Spares are roasted only on a fire already burning (a distilling fire, after its pot comes off). Rejected: lighting to roast spares, because the smoke draws the patrol and the cost is a capture, not a poison roll.

### D8. Step the sticks
The bot steps `Asador.advance` on every burning fire each step (an empty sticks returns at once), so a run with `--fish=0` is unchanged.

### D9. On for the careful and the rusher
`fish` -1 plays the policy's own: careful and rusher fish and roast (the rusher only with what it has and fires already lit), novice and idle do not. `--fish=0|1` forces it off or on for every policy, as `--water` does.

## Reference games

`reference/` was not cloned in this checkout; the file and function names are the ones `a-la-brasa` (SPD) and `el-recado` (DCSS) recorded, and Brogue CE's `explore` in `Movement.c`. Ideas only.

- **Shattered Pixel Dungeon** (`items/food/MysteryMeat.java` `MysteryMeat.effect`, `items/food/ChargrilledMeat.java`): raw meat rolls a bad effect, and fire makes it safe. Borrowed for the bot: raw food goes to the fire before it is eaten when a fire is at hand. The hero does not fish; nothing else borrowed.
- **Brogue CE** (`Movement.c` `explore`, `travel`): autoexplore heads for items it has seen. Borrowed: the bot picks up a fishing tool only where it knows one lies (its sight rule). Brogue has no fishing or cooking.
- **DCSS** (`travel.cc` `_stop_travel` reasons): travel and autoexplore stop when a threat comes into view. Borrowed: any threat ends the fishing wait (the bot's own interrupts, unchanged).
- **Don't Starve Together** (wiki pages "Fishing Rod", "Cooking", "Campfire"): players fish when the pantry runs low and cook at a fire already burning rather than building one per meal. Borrowed: fish for a need, roast on a lit fire first. Rejected: fishing as an idle pastime, which in our game is time the norte and the patrols punish. No numbers or text from DST.

## Risks / Trade-offs

- Fishing for spares can walk the bot away from its raft while it waits; the walk back costs seconds when the window opens.
- A fire lit to roast is smoke for a patrol; the rule keeps it to needs with no light near, but a boat out of sight can still see the smoke.
- The bot has a line only where one lies (the stranded boat's 40 %, the pescador's kit, the trader) or a spear from a bench (islands 1 and 2), so most of its fishing happens with a line found on the first islands.
