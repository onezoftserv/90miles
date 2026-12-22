## Why

`docs/CHARACTERS.md` "Minor NPCs" lists *Los otros balseros*, a group of 2–3 on any beach who compete for coconuts and driftwood and can be traded with, helped (they join as extras in the ending) or robbed (morale −20, they remember you). `docs/ISLANDS.md` gives the coast cay their camp (50%) and says the fishing village always has them. Set pieces 2 (the other raft), 7 (la cola) and 15 (the wedding) all wait on them. Until now every person met on an island is alone, wants nothing the party wants, and cannot be wronged.

## What Changes

- **The camp** (`set_pieces/balseros_camp.tres`, NPC `otros_balseros`): from island 2 to 5, on one island in two (its own dice; never at run seed 0; always in the fishing village), at most two islands a run, a group of 2 or 3 camps on the beach by a palm: the one who talks, one or two mates drawn from a pool of looks, and a pile of what they have (2 inner tubes, 2 coconuts, 2 driftwood).
- **They compete.** By day a mate walks out every 45 s for one coconut off a palm or one piece of the island's driftwood and brings it to the pile: at most 3 of each a stay, never a palm's last coconut, never what a player laid down, never anything within 3 tiles of a player.
- **Trade** by the built trade panel: inner tubes, coconuts and driftwood. What is sold leaves the pile.
- **Help.** Their one favour: 2 rope to lash their raft. It pays an inner tube and 10 Ánimo, drops their prices, and they are in the ending's credits.
- **Rob.** A 2 s hold on the pile takes all of it. Every living player on the island loses 20 Ánimo, and the group remembers for the run: no trade, no favour, and on a later island they know the party, keep no pile in sight and say so. The credits remember it too.
- **Solo:** one player trades, helps or robs alone; nothing needs a teammate.
- **Every peer** sees the same camp, mates, walks and pile; a joiner gets them as they stand.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: ADDED "The other balseros' camp", "The other balseros compete", "Helping the other balseros", "Robbing the other balseros".
- `coop-networking`: ADDED "The other balseros on every peer".
- `art-pass`: ADDED "The other balseros' look".
- `endings-progression`: ADDED "The other balseros in the credits".

## Impact

- New: `scripts/npc/balseros_data.gd`, `scripts/npc/balseros_keeper.gd`, `scenes/npc/balsero_mate.gd`, `scenes/npc/balseros_pile.gd`, `resources/npc_balseros_otros_balseros.tres`, `resources/npc_trader_otros_balseros.tres`, `resources/npcs/otros_balseros.tres`, two dialogue files, `resources/set_pieces/balseros_camp.tres`, looks.
- Changed: `scripts/npc/npc_keeper.gd` (the role), `scripts/npc/npc_look_data.gd` (walking frames), `scenes/levels/sandbar_island.gd` (its laid pick-ups, read only), `resources/hud_text.tres`, `tests/helpers/run_bot.gd`.
- Later changes: the other raft at sea, and set pieces 2, 7 and 15, on this group.
