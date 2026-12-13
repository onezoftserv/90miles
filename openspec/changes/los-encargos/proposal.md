# Proposal: los-encargos

## Why

Yunior (`yunior`) hides on a cay, joins when fed and makes *El Niño* play when he reaches land, but `docs/CHARACTERS.md` gives him two quests that are not built: *El teléfono* (a solar charger from the wreckage; he calls his mother on the final island, and whether the call connects depends on the ending) and *Tío* (he asks the party to look for his uncle; the uncle's body is on a later island, and the players can tell him or lie). Without them he is a needs-only companion, and the choice the design calls the heart of his story (tell a twelve-year-old the truth, or not) is missing. The companions' favours have no way to be paid once a companion has joined, either: favours are paid only to standing NPCs.

## What Changes

- **Two quest items.** `cargador_solar` (a solar charger with a cracked panel, from a backpack the tide brought in) and `reloj_del_tio` (a wind-up Russian watch, still ticking, from the wrist of a skinny man in a blue cap beside what was left of a raft). Oddities, never random loot, each with a hand-drawn icon.
- **Laid only for him.** New `FoundPage.while_flag`: a found page laid only while that run flag is set. While Yunior travels with the party (`companion_yunior_alive`), the charger lies beside the flotsam line and the watch beside an empty raft, once a run each, on the first island from 3 on that loads with that point (so never on the island he joined on, which loaded before he joined).
- **A companion's favours through its talk point.** A joined companion's own favours (its NPC's quests) are paid with the hold on its talk point, as a standing NPC's are: the prompt reads the favour's own words, and the host takes the step's items, applies the rewards and sets the done flag (one code path with the standing NPCs' favours).
- **Tell or lie.** New condition kind `ITEM_IN_HAND` (the actor holds the item in the selected slot). Holding the watch at Yunior's talk point: "Darle el reloj del tío a Yunior": he is told, the watch is his, and the teller loses 15 morale. Carrying it with anything else in hand: "Decirle a Yunior que no lo has visto": the lie, the watch kept; the truth can still come later, never the other way round. His chat changes after either.
- **The call on the last island.** New `CompanionData.last_island_call` and `last_island_call_flag`: once a run, on the journey's last island, while the flag is set, the companion calls out that line (at landing, or as the flag's favour is done there). Yunior, once his phone is charged: one bar, "Mami", the call drops.
- **The endings read his errands** (his own ending roles, with conditions on the run's flags): in *El Niño* the phone finds signal ashore and shows his mother's message from eleven days ago; told, he wears his uncle's watch; lied to, he looks out to sea for a blue cap. In *Devuelto* the call connects from the cutter's deck ("Mami, nos viraron. Pero 'toy vivo."). Lost in *Los que llegamos*, the empty chair's phone has the charger plugged in.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: Yunior's two quests, a joined companion's favours through its talk point, telling or lying, the last-island call, and his errands in the endings (all ADDED requirements).
- `crafting-inventory`: a found page that waits for a run flag (ADDED).
- `content-data`: the `ITEM_IN_HAND` condition kind (ADDED).

## Solo

One offline player feeds Yunior on his cay, finds the charger by the next reef's flotsam and hands it over, finds the watch by an empty raft and either holds it out (he is told, the player loses 15 morale) or talks to him with it in the bag (the lie, the watch kept), and on the last island hears him call. `test_los_encargos_solo.gd` plays it through the real shell; `test_los_encargos.gd` holds the rules (the condition, the waiting page, the favours' order and prompts, the call, the ending lines); `test_los_encargos_net.gd` checks a client paying through the host, the prompts on the client and the call heard there.

## Impact

- Data: `items/cargador_solar.tres`, `items/reloj_del_tio.tres`, two icons (`tools/art/fixes/items`, built into `assets/art/items`), `found_pages.tres` (two rows), `npcs/yunior.tres` (three favours, the call fields, roles), `dialogue/yunior_talk.tres` (prompts, done lines, chat variants, the call, ending lines).
- Code: `FoundPage`/`FoundPages` (`while_flag`), `ConditionData`/`ConditionCheck` (`ITEM_IN_HAND`), `CompanionData` (call fields), `CompanionKeeper` (favours at the talk point and in its prompt, the call), `NpcKeeper` (`settle_favour`, shared by both paths).
- No generator change: no island changes shape or loot. The run bot never talks to NPCs, so Yunior never joins its runs and nothing is laid there; no band moves.

## Out of scope

- A drawn body by the raft: the uncle's death is told by the watch's card and Yunior's lines; the empty raft already on every reef stands in for his.
- The shipwreck reef's El ahogado (the islands thread's chain): if it lands, it can name the watch's row as its point.
- Dialogue choices on a panel: the choice is made with what the player holds, as every other hand-over.
