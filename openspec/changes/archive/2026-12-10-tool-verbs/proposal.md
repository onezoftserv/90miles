# Proposal: tool-verbs

## Why

`docs/ITEMS.md` promises that tools do things (the shovel-oar digs, the machete cuts, the knife pries), but the interact button does the same thing whatever the player carries, and the selected slot only matters for the use button. The study's "La herramienta manda" (engagement review, wave 1) asks for the one rule that makes those promises real: the tool in hand changes what E does on the same target. "Dig a buried cache" is merged in as the first thing worth digging for.

## What Changes

- **The item in hand.** The item in the selected strip slot is the one in the player's hand. Each peer's strip sets it on its own player at once and tells the host when it changes (`CoopSession.hold_slot`); the host keeps it on that player's body (`PlayerBody.held_slot`) and reads it when an interaction asks. A body with no strip (a test body, a bot without a HUD) has nothing in hand.
- **Tool verbs are data.** `game/resources/tool_verbs.tres` lists rows: a kind of target, the capability the item in hand must have, the prompt verb, the hold (a time of its own or a share of the target's) and the wear. An interactable names its kind (`Interactable.tool_kind`). No row names an item id, so a new blade or shovel needs no row and no script. Three kinds ship:
  - `buried_cache`: an item that digs (the shovel-oar) opens it in 1.5 s, 1 use ("Cavar").
  - `palm`: an item that cuts a path (the machete) knocks a coconut down in half the climb's hold for no energy, 1 use ("Tumbar coco de la mata").
  - `harvest` (a pick-up with a harvest hold: a lobster in its trap, rope on a wreck): a blade (knife or machete) halves the hold, no wear ("Sacar").
- **With no tool nothing changes.** A target's own verb, hold and cost stay exactly as today when the item in hand has no row for it, when a row would only scale a hold the target does not have, and when the hand is empty.
- **Buried caches.** After an island is built, 6 islands in 10 get one patch of disturbed sand with two crossed sticks on a free beach cell: at least 8 tiles of walking from the landing and 2 tiles clear of everything else. Bare hands open it in 6 s for 5 energy ("Escarbar"); it opens once and lays two different things from `buried_caches.tres` beside the hole (rope, rags, a can, nails, a jug, a lighter). The cells come from the layout alone, so every peer has the same caches with nothing sent; only "cache N is open" is sent. The secret cay has none.
- **The prompt names the verb.** `[E] Cavar la arena removida` with the shovel-oar selected, `[E] Escarbar la arena removida` otherwise; the ring fills over the hold that tool leaves.

## Solo

Every rule here is a one-player action: one offline player selects a tool and holds E. A cache never needs the shovel (bare hands open it, slower and for energy), so no solo run is locked out of one. Tests with exactly 1 player, offline: `test_tool_verbs.gd`, `test_buried_caches.gd`; host and client: `test_tool_verbs_net.gd`.

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Dig with a digging tool | 1.5 s, 1 use | `tool_verbs.tres` |
| Machete on a palm | half the climb's hold, no energy, 1 use | `tool_verbs.tres` |
| Blade on a harvest hold | half the hold, no wear | `tool_verbs.tres` |
| Islands with a cache | 0.6, at most 1 | `buried_caches.tres` |
| Bare hands | 6 s, 5 energy | `buried_caches.tres` |
| A cache holds | 2 different rows by weight | `buried_caches.tres` |

## Calls made without the owner (review after playing)

1. **Selection now is holding, for the interact verb only.** `inventory-hud` "Selection is not holding" is narrowed: creatures, theft, recipes and uses still read the whole inventory; only the interact verb reads the hand. The study doc asks for exactly this.
2. A speed-up never wears the tool (the knife starts in the first slot, and wearing it on every lobster would be a surprise); a different job (digging, knocking a coconut down) does.
3. The host learns the hand through a reliable request that is not rate limited: it sets one integer after a range check, and a dropped one would leave the host on the wrong tool until the next change.
4. Caches are rolled from the layout's rows and its place in the journey, not from the run seed, so no peer needs anything it does not already have. A handmade island therefore buries the same spot in every run at the same journey position.
5. The digging verb needs `DIG`, which only the shovel-oar has, and nothing lays a shovel-oar yet (Papo's craft is not built). Until then every cache is opened by hand; the row is tested with a shovel-oar given to the player.
