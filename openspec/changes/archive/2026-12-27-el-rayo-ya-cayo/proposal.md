## Why

With "Escribir en pantalla lo que suena" on, every row stays 2.5 s. A bolt falls 1.5 s after its mark, so for the last second the corner says "Viene un rayo" beside the "Trueno" of that same bolt: whoever cannot hear it gets out of the way of a second bolt that is not coming. Seen on 2026-12-27 in a whole run, on the storm key and at sea, and read in the code by the thread that files the finished changes.

## What Changes

- "Viene un rayo" / "Bolt coming" stays written for as long as the bolt takes to fall, 1.5 s, and goes as it falls.
- Any sound of the bank can say how long its words stay; all the others keep their 2.5 s.

Found the same day, and mended with it: a guest whose host has just gone wrote an error a frame until the "se fue" screen came, because the small words beside the bars asked a closed line who the host was. Nothing on screen changes.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: a new requirement beside "A bolt's warning in writing", "A bolt's warning goes as the bolt falls".

## Impact

- `game/scripts/audio/sound_data.gd` (`caption_s`), `game/resources/sound_bank.tres` (`ground_crackle`), `game/scenes/ui/written_sounds.gd`, `game/scripts/ui/meter_why.gd`.
- Tests: `test_sonidos_por_escrito.gd` (one player, offline), `test_hud_screens.gd`.
