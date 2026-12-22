# los-pies-de-el-loco: El Loco gets off his battery

## Why

The rocky cay played as one whole stay (2026-12-22, both faces, seeds 3, 5 and 8). Its one person is El Loco, at the radio cave, and nobody could talk to him: he stood on the very cell of his own truck battery. Both rules look for the free cell nearest the cave, so they nearly always pick the same one. The battery was hidden under his feet, and at that distance the interact button goes to the first one listed: "Cargar Batería de camión". The way to talk to him was to drag the battery off first, which no first-time player would guess, and the battery is what his radio needs.

## What Changes

- Nobody stands on a heavy find of the island or on the cells round it: not El Loco, not any other person, not a balseros camp. He stands by his cave as before, two tiles or more from the battery, which now lies in plain sight.
- The finds themselves do not move.

## Capabilities

### New Requirements

- `island-generation`: "Heavy finds and the people".

## Impact

- `game/scripts/interaction/heavy_loads.gd` (`laid_cells`), `game/scripts/npc/npc_keeper.gd` (`finds_take`), `balseros_keeper.gd`. The host places people and tells the peers, as it did; nothing new is sent.
