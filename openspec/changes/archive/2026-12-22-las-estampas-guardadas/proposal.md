# Proposal

## Why

The third finding of the 2026-12-22 afternoon review. The "Finales" side of the Recuerdos page is a list of names with an empty half beside it, though every ending has a picture (`las-estampas`) that is seen once, for as long as its scene is read, and never again.

The two windows that open over the settings, "Comodidad" and "Sonido", are also the only ones that leave what is behind them at full light: two panels of the same colour, one's "Volver" under the other's.

## What Changes

- On "Finales" the focused ending shows its picture, with the player's own look in it. One not read yet shows an empty page.
- What belongs to the keepsakes (the level, the record) shows on their side alone, and the log moves under the endings' names.
- "Comodidad" and "Sonido" dim what is behind them, as the other windows do.

## Capabilities

### Modified Capabilities

- `endings-progression`: one requirement is added.
- `ui-shell`: one requirement is added.

## Impact

`ending_stamp.tscn` and its script (new), `recuerdos_screen`, `ending_picture.gd` (`for_album`), three fields in `ending_art_data.gd` and the three endings with company, `comfort_screen.tscn`, `sound_screen.tscn`. The profile is read as before and nothing is added to it. Tests in `test_las_estampas_guardadas.gd` (one offline player).
