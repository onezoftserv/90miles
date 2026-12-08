# Design: coop-hands

## Context

The owner asked for co-op that is more than proximity: roles, shared and contested resources, revive and downed states, dependence on the raft and ashore. `la-travesia` already scales food, water and the raft per head and shows teammates' thirst on the HUD. This change adds the verbs that let a party act on that: give, save, watch, bail.

The rule from `CLAUDE.md` holds for every decision below: solo is a first-class mode, so each rule states what one player gets, and no rule takes anything from a solo run that it has today.

## Reference games

The `reference/` folder is not cloned in the checkout this change was written in, so nothing was read from the three roguelikes' sources for it. What follows cites only what `docs/REFERENCE_DST.md` and the earlier changes' design documents record; no code, data table or text was copied from any of them.

**Shattered Pixel Dungeon, Brogue CE, DCSS**
- All three are single-player. None has a second player to hand an item to, to revive or to crew a boat with, so they have no direct model for these four rules.
- *Borrowed, from earlier changes' notes:* the wording rule that tells "not now" from "never" in a refusal (DCSS `can_quaff` and `_uselessness_desc`, recorded in `damage-feedback` design.md). The hand-over's refusals name the reason and the teammate ("Papo no puede con más peso.") instead of a generic "Ahora no se puede.".
- *Borrowed, from earlier changes' notes:* showing waste before the use, from the meter's headroom (Brogue `itemDetails`' food check, recorded in `damage-feedback` design.md D11). The nudge is the same idea turned to the party: the line says before the drink that someone else would get more from it.
- *Borrowed, from earlier changes' notes:* warnings worded and timed by how near the danger is (DCSS `dat/dlua/lm_tmsg.lua` `TimedMessaging`, recorded in `crossing-gameplay` design.md). The vigía moves those same warnings earlier; it adds no new kind of warning.
- *Kept:* a newer float pushes the older ones over the same body up (SPD `FloatingText.push`, as `ChangeFloats` already records); the hand-over's float joins that stack.
- *Rejected:* folding repeated floats into one with a count (Brogue's message folding, recorded as left for later in `damage-feedback` design.md). One press hands one unit, so there is one float per hand-over.

**Don't Starve Together** (`docs/REFERENCE_DST.md`; wiki pages named there)
- *Telltale Heart* ("Revival by a teammate"). *Borrowed:* the reviver gets a morale reward, "a co-op bonus that solo does not need", which the notes already recommended. *Rejected:* the heart's health cost to the reviver (our revive already spends a cup of fresh water, the scarcest thing in the run) and the revived player's lost quarter of max health, which the notes reject for normal play because it clashes with permadeath per run.
- *Ghost Characters* ("Ghost form and haunting"). *Borrowed:* each dead-but-recoverable teammate slowly drains the living players' morale, which pushes the team to revive. Ours is per downed teammate, because our dead stay dead; the existing −30 on a death is the larger, final cost. *Rejected:* a cap on the total drain (a party has at most three downed teammates, and three down is meant to feel desperate), haunting, and the dropped-inventory pile, which the notes say needs its own change.
- *Leak* ("Boat health and leaks"). *Borrowed earlier* by `crossing-gameplay`: a leak that drains until a rider plugs it. This change adds only that the rider who is already bailing gets faster, so a crew settles into one bailer instead of everyone running to every leak.
- *Oar* ("Oars"). *Kept from the notes:* no held station is needed to cross, "because it keeps solo viable". The vigía is a held station, so it only adds lead time and is never required: every beat is still warned at its usual time with nobody at the bow.
- *Rejected:* DST's giving by dragging an item onto another player with the mouse. We have no pointer-driven inventory; a held button on the selected slot is the gamepad-first form of the same idea. Our own words and numbers throughout.

## Decisions

**D1. A new button for the hand-over, not the use button or the interact prompt.**
`use_item` on a teammate already means "use this on them" (a cure, a reviving cup). Reusing it would make a bandage beside a bleeding teammate ambiguous. Interact on a standing teammate would put a prompt on every player all the time and compete with pick-ups, sites and the raft. `give_item` is G on the keyboard, next to F, and Y on a gamepad, next to X; both were unbound (`docs/CONTROLS.md`, `test_input_map_hud.gd`). It is held for `handover_hold_s` (0.4 s) so a brush of the button gives nothing away.

**D2. The host moves the item; the request names a slot and a peer.**
`CoopSession.request_give(slot, target_peer)` is `@rpc("any_peer", "call_local", "reliable")`, rate limited like a use. `give_for` runs `HandOver.check` on the host's own state: the giver stands and is not a captive or at sea, the slot holds something, the receiver is another player who stands within reach, the item is not a keepsake, and the receiver has the weight and a slot for it. `Inventory.hand_unit` moves exactly one unit with the uses it has left. The client's HUD runs the same check on the state it sees and shows the refusal line without sending; if the state moved under it, the host answers the asker with the reason (`receive_give_refused`).

**D3. One unit per press.** A stack is handed one at a time. It keeps the float honest ("+1 Coco") and makes giving away the last coconut a decision. Holding the button does not repeat.

**D4. Keepsakes stay with their owner; nothing changes hands at sea.** A keepsake's effect belongs to its holder (the Medalla's free revive is set on their meters), so moving the item would lie. At sea items cannot be used (`inventory-hud` design D11) and the crossing's jobs own the buttons, so the hand-over is refused there with the same "En plena travesía no se puede.". Both are open to the owner.

**D5. The reviver's morale is paid by the host where the use is applied.** `CoopSession.use_for` notes whether the target was downed before the use and standing after it, and adds `revive_morale` (15) to the acting player. A solo player who drinks a cup during a last stand is their own target, so nothing is paid. A free revive (the Medalla) has no reviver.

**D6. The downed drain is a rate in the meter context.** `PlayerBody` counts the session's other players who are downed, alive and in play, and writes `count × downed_teammate_morale_per_s` (4 a minute each) into `MeterContext.downed_morale_drain_per_s`; `SurvivalRules.morale_rate` subtracts it from whatever else applies. Only standing players pay. Company still counts, so sitting beside a downed friend nets −2 a minute, and walking away to fetch water costs the full −4: the pull is toward the downed player, which is right. A downed player lasts 90 s, so one full downed timer costs each teammate 6 morale, and saving them pays the reviver 15.

**D7. The numbers of D5 and D6 live in `party_tuning.tres`**, with the hand-over's hold and the nudge's thresholds, in a "Hands" group. They are party rules, not one player's survival rates, and the file is already the per-head tuning.

**D8. The vigía is a place, not a prompt.** A rider is on watch while aboard, untied, on their feet, connected, not paddling, and within `vigia_reach_tiles` (0.5) of their deck's bow spot (the middle of its north edge, a quarter tile in; on a board route, the nose of their own board). After `vigia_stand_s` (2 s) of that they are the lookout until they stop counting. One lookout serves the whole party. No button is held, so the lookout keeps both hands for a leak or a fin within reach; what they give up is the paddle and the lashing. The starting spots and the paddles are outside the reach, so a crew that does nothing has no lookout and every earlier crossing scenario stands as written.

**D9. What the lookout changes.** With a lookout:
- a fin is warned `shark_lead_s + vigia_lead_s` (7 s) before its strike instead of 5, with its shoo point;
- a rock or debris is called `vigia_lead_s` (2 s) before it shows at the sea's north edge: a mark at that edge in its lane, and "¡Piedra al frente! Rema." or "¡Palos al frente!" on the crossing's warning line;
- the squall's two lines come 2 s sooner.
Flotsam is not called early: it is a prize, not a warning. The host decides who the lookout is and which beats were called early, and sends both in the crossing's play state, so every peer shows the same thing. A joiner gets them with the next resync, within a second.

**D10. The achicador is a window on the rider.** When a rider's hold plugs a leak, the host notes `elapsed + achique_window_s` (10 s) for them; until then their plug hold is `plug_hold_s × achique_hold_factor` (1 s). Each plug renews the window. `Interactable.hold_time_for(by)` lets the hold time follow who holds, and both the host's `InteractionHold` and the HUD's ring ask it, so the ring fills in the time the host will take.

**D11. The nudge replaces the effect line; it never refuses.** `HandOver.needier` finds the neediest teammate within `nudge_radius_tiles` whose thirst (for a drink) or hunger (for a meal) is under `nudge_teammate_below` while the player's own is over `nudge_own_above`. The strip shows `needs_more` with their name where the effect line would be. The use still goes on the player if they press it: the game says what it sees and leaves the choice.

## Solo, rule by rule

| Rule | With exactly 1 player |
| --- | --- |
| Hand-over | No receiver exists: the button does nothing, no line shows, the item line has no give key. |
| Reviver's morale | The only revive is one's own during a last stand, which pays nothing. |
| Downed drain | Health 0 is a last stand or death, never "downed", and there is no teammate to count. |
| Vigía | The rider can stand watch and still plug and shoo within reach; they cannot paddle or tie down meanwhile. |
| Achicador | The rider's second leak within 10 s takes 1 s. |
| Nudge | Never shown. |

## Risks

- **The lookout may be too cheap in a party of four**, where one rider has little to do. If so, raise `vigia_stand_s` or let the watch lapse during the squall's blow. Data only.
- **The downed drain on a crossing.** A rider downed aboard drains the crew while nobody can use an item at sea. It is at most 6 morale over the timer; left as is.
- **Line length.** "Coco · [F] Beber · [G] Dar: Papo" is 32 of 41 glyphs. With a long item or name the give part drops the name, then drops out; the button still works.

## Open questions for the owner

1. Should keepsakes be giveable (a Medalla handed to the weakest player)?
2. Should items change hands at sea, where they cannot be used?
3. Is the reviver's +15 enough against a cup of water, or should the revived player also thank them with a line?
4. The new lines are drafts for the voice pass: "Vigía en la proa: se ve más lejos.", "¡Piedra al frente! Rema.", "¡Palos al frente!", "A %s le hace más falta.", "%s no tiene dónde meterlo.", "%s no puede con más peso.", "Eso es tuyo, no se da.".
