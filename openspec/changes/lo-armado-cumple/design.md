# Design: lo-armado-cumple

## Decisions (each with its reason)

- **D1 The everyday crab reads lamps as the red one does.** `NightThief` asks the same `RaidLights` that `NightRaid` asks (what covers it, whether a step goes deeper in, what lies by a lamp), so there is one rule for what a lamp's light does to a crab. It is a field of the creature's data (`fears_lamps`), because the same machine runs the ship's rats, and their requirement and their card name only a fire. The lights are read once for each look for food, not once for each pick-up.
- **D2 The cliff takes a small fire.** The fishing boat's sure stop and the guard's 20 seconds were built for a fire on the cliff, and the only fire a player can light by hand could not stand there. A cliff cell is ground a player walks on, the drop starts at the water's edge, and a fire has no body to bump into, so it neither hangs over the sea nor closes a way. Only the small fire: nothing else gains by standing there.
- **D3 Floating is data (`ItemData.floats`).** The sea asks the item, not a list of names. The empty cooler has it too, because its card says so. A thing that floats stays in its own cell instead of drifting: under the king tide that cell is shallows a player wades into, so it is never out of reach and never in somebody else's way. A pit the king tide floods keeps it as well: it would be odd that burying a bundle lost what leaving it on the sand saves.
- **D4 It rains when the sky says it rains.** `ClimateState.rain` is what the still already read. The recipe's named weather still counts, so a test or a future island may name one.
- **D5 A rack refuses what is rotten and speaks when it rots.** Refusing at the press is the honest moment. For what turns on the line, the rack told the player the sun was drying it, for ever. The state is synced, because the freshness it comes from is the host's alone.
- **D6 A red crab in a trap is one raw crab.** The decision was to give what a killed one gives, and on this main a killed one gives nothing (its `loot` is empty since the raid became many bodies). A trap that spends a use on nothing would be a new broken promise, so the trap has a yield of its own (`trap_loot`) and what a killed one leaves is not touched: that is the raid's balance and somebody else's.
- **D7 One question for a roof.** Sleep read the hut's cells and the rain read `is_roofed`, which also knows a ship's rooms. Sleep now asks both. The ground under the ship where the camp is has no deck, and stays no bed.
- **D8 A light that would go nowhere is refused before it is spent,** by the host, with the check every peer's HUD already makes. The HUD of a client works the landing out from the way its own body last moved; if the host saw it otherwise, the host decides, as for every use. The strip works its dimmed slots out again only when what the check reads changes, so where the player stands and faces is now among those inputs while a light is in the bag: a flare that was dim at sea is bright on the first step of sand. The flare's line says to come closer to land and not to face it: far out, facing the beach is refused as well, and whoever swims to the beach faces it.
- **D9 The bare hand is stung.** The requirement says a bare-handed strike stings the striker, but any fist kills a man o' war (2 health) and the sting ran only on one left alive. `CreatureBrain.on_killed` is the last word of a creature to the blow that kills it; only the man o' war uses it. The weapon wears after the blow has landed, not before, or a knife on its last use would already be gone when the creature looks at the hand. "Un palo" went from its texts, since a stick of driftwood is no weapon and gets you stung.
- **D10 The descriptions go in the libreta, not under the prompt.** The page scrolls and wraps, and is read with time. The prompt is one row over a player at work. The raft's own description is still unread: its row is in the way out's list, which already says what it takes.
- **D11 Words.** Each card names only what the code does. The gloves say they have to be on, because a carried pair does nothing. The rag names what it is made into. The flare says what it does not do. The gull's half of the robbed trap's line is the night, because gulls sleep and no fire scares them. The oyster roots' place says gloves, as the oysters' card does: it promised that a knife saves the hand, and no knife ever did. The king tide's warning says "suelto", because a tied bundle stays.

## What this moves (no number was changed)

- A lamp now protects food, a trap's bait and whoever holds it from the beach's crabs, for as long as its kerosene lasts. Nights with a lamp are easier than they were.
- A snare or a net can now catch something on an island with red crabs and no everyday ones. A snare that noted a hutía and both kinds of crab picks among three instead of two, so the hutía's share falls from a half to a third there.
- A bare hand that clears a man o' war now pays 8 health and the sting.
- The freighter's rooms save the wood of a night's fire.

## Reference games

- `reference/` is not cloned on the machine this was built on, so Shattered Pixel Dungeon, Brogue CE and DCSS were not read for this change, and the Don't Starve Together wiki was not opened either. No mechanic here is new: each one already existed, with its own references in its own change (`la-chismosa`, `la-marea-viva`, `salpreso`, `el-lazo`, `bengala`, `la-aguaviva`, `rest-and-sleep`), and this makes its card and its code agree.

## Solo

Every change is the lone player's first: `test_lo_armado_cumple.gd` and `test_lo_armado_cumple_solo.gd` run with exactly 1 player offline, on generated islands where the island matters. What a client must see is in `test_lo_armado_cumple_net.gd`.

## Risks

- The libreta's ground list is taller. It scrolls, and an empty bag lists one recipe.
- `hud_text.tres`, `creature_data.gd` and `item_user.gd` are shared by many open pieces of work and may conflict in a merge; the new refusals and lines are appended.
