## Why

`docs/ISLANDS.md` §"Set pieces" lists set piece 10, "The bale": on any crossing, 5% of the time, "a floating bale of something wrapped in plastic. Take it: smugglers come looking (rob or trade). Leave it: nothing." `docs/CONTENT_MANIFEST.md` names its id `the_bale`. It waited on the smugglers, and `los-lancheros` (#259, #303) has built them as a standing NPC whose deal tows the next crossing and whose robbery takes what the party carries. Nothing yet hands the party a choice at sea whose price comes later on land, and no set piece is rolled on a crossing.

## What Changes

- **The set piece** (`set_pieces/the_bale.tres`, "El fardo"): the first set piece of a crossing (`SetPieceData.context` CROSSING). On one crossing in twenty (its own dice from the run seed and the island left; never at run seed 0), from the first crossing on, once a run, a bale floats down a lane. Never on the final crossing (no island comes after it for anyone to come looking on), never on a swim (no deck to haul it onto).
- **The bale** (`fardo`, ITEMS): a heavy bale wrapped in black plastic and tape, contents never named, stacks 1 and weighs 5 (of the bag's 30), no use, never laid, sold or traded. It is a flotsam piece of its own, appended to the crossing's flotsam table with weight 0 like the bottle: the table's weighted draw never deals it (its fallback now skips weight-0 rows), and every other piece keeps its index on the wire.
- **On the crossing.** The host adds its beat to the plan in an open gap (the extras' rule: the pacing's minimum on both sides, outside the calm start, a squall's blow and the reef line) before the cutter's, the Strait's and the tiger's passes, so their windows clear it by their own rules; a plan that still carries it sets `set_piece:the_bale:adrift`. Every rider reads «Viene un fardo flotando, envuelto en nailon negro... Eso tiene dueño.» as it comes on the sea. A rider aboard takes it with the grab hold every piece has; a swimmer's touch does not take it. Taken, it goes into the taker's bag (no free slot or over the weight limit: it keeps floating), the run flag `set_piece:the_bale:agarrado` is set and every rider reads «¡Subieron el fardo! El dueño lo va a venir a buscar.». Left, it drifts past: nothing.
- **Its owners come looking** (`lancheros_del_fardo`, "Los del fardo"): a second smugglers crew, served by the built smugglers role with three new fields on the smugglers file: a run flag they come for (instead of the run's own roll), a flag they set once they have met the party, and the deal's price item. They stand on a beach of every island the party reaches after the bale was taken (any chain, the drawn islands too; the buoy has no beach), ashore by night only, until they have met the party: a party that hides all night or leaves by day meets them on the next island. Their boat coming ashore tells every player on the island «Una lancha sin luces varó en la playa. Vienen por su fardo.» (a new arrival notice any smugglers file's talk may carry; the run's own smugglers carry none).
- **Rob or trade**, by the smugglers' built rule: seen (5 tiles, never hidden or under water), the island's roll says the deal or the robbery, half and half, and a Músico or El Chino always gets the deal.
  - **The trade.** A talk hears it; a second talk from a player carrying the bale hands over the bale and nothing else: the next crossing is towed 60% (the smugglers' tow, its own flag `fardo_tow`) and they shove off. A player without it is told there is no deal without the bale, and nothing is taken.
  - **The robbery** is theirs as built: 4 s after the call, everything but keepsakes and secret things from each player they saw still within 8 tiles, the bale with it.
  - Either way, and at dawn after being seen, they leave for good (`set_piece:the_bale:cerrado`).
- **Solo:** one player takes it, meets them alone and can hide, run or trade; nothing needs a teammate.
- **Every peer:** the bale's beat travels in the plan, a client's grab hold is completed on the host, the taker reaches every peer in the crossing's play state (the taken line), and the owners show, call, leave and arrive through the smugglers' built messages and the new arrival notice. A joiner gets the plan and the taken map with the crossing, and the owners with the island.
- **The look:** the bale's own hand-drawn 16×16 icon, floating cut at its waterline as every item piece; the owners' look is made of the built parts (`scenes/npc/looks/lancheros_del_fardo.tres`), with their go-fast boat beached beside them as the smugglers' is.
- **The run bot** never takes the bale (it is a choice, and the bot is not taught the smugglers); its crossing note says when one drifted past.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crossing`: ADDED "The bale adrift" (the roll, the beat, the lines) and "Taking the bale".
- `npcs-dialogue`: ADDED "The bale's owners come looking" and "The bale's owners: rob or trade".
- `content-data`: ADDED "A set piece of a crossing" (`SetPieceData.context` CROSSING read by the crossing; the smugglers file's three new fields).
- `crafting-inventory`: ADDED "The bale".
- `coop-networking`: ADDED "The bale on every peer".
- `art-pass`: ADDED "The bale's icon and the owners' look".

## Impact

- New: `scripts/crossing/crossing_fardo.gd` (`CrossingFardo`: the host's pass, the take, the lines, the play state), `scripts/crossing/fardo_tuning.gd`, `resources/fardo_tuning.tres`, `resources/set_pieces/the_bale.tres`, `resources/items/fardo.tres`, `assets/art/items/fardo.png` (hand source `tools/art/fixes/items/fardo.png`), `resources/npcs/lancheros_del_fardo.tres`, `resources/npc_smugglers_lancheros_del_fardo.tres`, `resources/dialogue/lancheros_del_fardo_talk.tres`, `scenes/npc/looks/lancheros_del_fardo.tres`.
- Changed: `scenes/crossing/crossing.gd` (the pass in the host's chain, the take, the swimmer's touch, the play state, a rebind), `scenes/crossing/crossing_hud.gd` (the bale's lines among the extras), `scripts/crossing/crossing_plan.gd` (`add_adrift`, the weighted draw's fallback), `resources/crossing_tuning.tres` (the bale's row, weight 0), `scripts/npc/smugglers_data.gd` and `scripts/npc/smugglers_keeper.gd` (`comes_for_flag`, `met_flag`, `price_item`, the arrival notice), `tests/helpers/run_bot.gd` (leaves the bale, notes it), `tools/art/item_icons.json`, both items `License.txt`.
- Tests: `test_el_fardo.gd`, `test_el_fardo_solo.gd`, `test_el_fardo_net.gd`; `test_item_sources` reads the bale's set piece; the item icon count.
- Docs: `docs/ISLANDS.md` row 10, `docs/ITEMS.md`, `docs/BESTIARY.md` #35, `docs/CONTENT_MANIFEST.md`, `TASKS.md`.
