# Proposal: coop-hands

## Why

On 2026-12-08 the owner asked for the redesign (`la-travesia`) to keep being built without waiting for answers, and asked specifically for better multiplayer interactions: co-op roles, shared and contested resources, revive and downed states, and how players depend on each other on the raft and ashore.

Today a party is four solo players standing near each other. Each one carries their own coconuts and drinks them, any rider does any job on the raft, a revive costs the reviver a cup and pays nothing, and a teammate lying downed costs the others nothing until they die. `la-travesia` made food and water scale per head, so water is contested, but the game never shows it.

## What Changes

Four small rules that make players need each other, each with a stated solo case. All numbers are provisional starting points and live in data.

**Hand-over** (coop-networking, inventory-hud)
- A new button, `give_item` (G, gamepad Y), held 0.4 s, hands one unit of the selected item to the nearest standing teammate within 1 tile. The host checks and moves it; a full or overloaded receiver refuses with a line that names them. "-1 Coco" floats over the giver and "+1 Coco" over the receiver on every peer.
- Solo: there is no teammate, so the button does nothing and the item line names no give key.

**Revive pays, the downed cost** (survival-meters)
- The reviver gains 15 morale when their use stands a downed teammate up. The revived player comes back as today, at 30 health with no other penalty.
- Each downed teammate drains every standing player's morale by 4 a minute while they lie there. The −30 on a death stays.
- Solo: a last stand is not "downed", there is no teammate to count and no reviver, so nothing changes.

**Raft stations** (crossing)
- *Vigía.* A rider who stands at the bow of their deck for 2 s, untied and not paddling, is the lookout: while there is one, the whole party sees each fin, rock and debris 2 s sooner and the squall's lines come 2 s sooner.
- *Achicador.* A rider who has just plugged a leak plugs the next one within 10 s in half the time.
- Solo: one rider can take either station. They cannot watch and paddle at once, which is the choice the station offers a lone rider.

**Who needs it more** (inventory-hud)
- When the selected drink or meal would go on yourself, your own meter is over 60 and a teammate within 5 tiles has that meter under 25, the effect line reads "A Papo le hace más falta." Nothing is refused.
- Solo: never shown.

## Capabilities

### Modified Capabilities
- `coop-networking`: the hand-over request and its host checks.
- `inventory-hud`: the give button, the give key on the item line, the refusal lines, the float, the nudge.
- `survival-meters`: the reviver's morale and the downed drain.
- `crossing`: the two stations and their state on every peer.

## Impact

- New: `game/scripts/interaction/hand_over.gd`; tests `test_coop_hands_solo.gd`, `test_coop_hands.gd`, `test_coop_hands_net.gd`.
- Changed in the slice: `inventory.gd`, `interactable.gd`, `interaction_hold.gd`, `press_timer.gd`, `player.gd`, `meter_context.gd`, `survival_rules.gd`, `party_tuning.gd` and `.tres`, `crossing.gd`, `crossing_hud.gd`, `crossing_hazards.gd`, `crossing_tuning.gd` and `.tres`, `crossing_text.gd` and `.tres`, `rescue_point.gd`.
- Changed outside the slice, kept small: `coop_session.gd` (the give RPCs, the reviver's morale in `use_for`), `inventory_strip.gd` (the give button, the line, the nudge), `change_floats.gd` (the float), `interact_prompt.gd` (one argument), `hud_text.tres` (seven lines), `project.godot` (one input action).
- No new autoload, no new scene, no save data. Nothing in `game/` depends on the backend.
- Not in this change: a controls card row for the give button, giving at sea, a station for board paddling crews, the owner's voice pass on the new lines.
