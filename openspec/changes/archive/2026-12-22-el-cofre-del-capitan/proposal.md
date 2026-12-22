# Proposal

## Why

The freighter's cabin is promised as the reef's one real choice (ISLANDS §8: "A sealed chest: pick one of three (binoculars, fishing net, solar charger); the others lock"). Since `el-casco-por-dentro` a player can walk to the cabin, over the rotten passage or round by the stern, and finds the binoculars lying on the floor. There is nothing to decide.

## What Changes

- **The captain's chest** stands in the cabin of every shipwreck reef: three drawers on one latch. A player opens one and keeps what is in it; the other two lock for the run. The binoculars, the cast net, or the solar charger.
- **The binoculars leave the cabin's floor.** They are in the chest, so having them now costs the net and the charger.
- **The solar charger does something.** Until now it was only for Yunior. By day under a clear sky, "Cargar" (10 s) plays a couple of songs on the dead phone hanging from its cable: +6 Ánimo to every player within 5 tiles, once a day, never spent. Yunior still wants it.
- **Set pieces aboard a ship.** A ship's plan may name the set pieces she carries and their spots, as a hand-drawn island names its own.
- **Solo:** one player opens any drawer; no key, no second pair of hands. The way in is the price.

## Capabilities

### Modified Capabilities

- `island-generation`: set pieces aboard a ship; the captain's chest; the shipwreck reef's loot.
- `crafting-inventory`: the solar charger in the sun.
- `art-pass`: the captain's chest drawn.

## Impact

New: `set_pieces/cofre_del_capitan.tres`, `SetPieceProp`, `cofre_look.tscn`, the sheet `cofre_capitan.png`. Changed: `HullPlanData.set_pieces`, `hull_carguero.tres`, `FreighterPainter`, `PoiPlacer`, `IslandLayoutWriter.dress`, `casco_carguero.tres`, `cargador_solar.tres`, the HUD's words. Tests: `test_el_cofre_del_capitan*.gd`.

**Seeds.** On a shipwreck reef the binoculars' row is gone, so what is laid after it moves. No other island changes.
