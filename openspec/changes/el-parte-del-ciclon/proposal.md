# el-parte-del-ciclon: the hurricane's warning is read

## Why

The storm cay played as one whole stay (2026-12-22, both faces, seeds 3, 5, 8 and 11). At the hotel there is no Rosita: "Aquí nadie te avisa cuando viene el ciclón", and the only voice that does is the player's own. Timed on the running game, that line went up 0.1 s after the island loaded, under the crossing's black, and the hotel's landing line replaced it at 1.5 s; the picture cleared at 2.0 s. Nobody ever read it. What they read was that there is a hotel, with nothing on where: it lies 17 to 29 tiles from the landing and the view shows 11 up and down. A first-time player had a countdown in the corner, no word on what to do about it, and four minutes later no roof.

## What Changes

- The hurricane's three lines and every landing line wait until the player can see: not under the crossing's black, a sleeper's closed eyes or a screen over the run.
- A landing line also waits for what the player is saying to be over, so the hurricane's warning is read whole and the island's line comes after it.
- A landing line may name which way the island's signature place lies. The hotel's does: "¡Un hotel a medio hacer, allá pa'l sur! Si aguantó tanto ciclón, aguanta otro con nosotros adentro."

## Capabilities

### Modified Requirements

- `ui-shell`: "Telling the half-built hotel" (the line names the way).

### New Requirements

- `ui-shell`: "Nothing is said in the dark".

## Impact

- `game/scenes/ui/hurricane_watch.gd`, `variant_watch.gd`, `run_hud.gd` (`screen_covered`), `game/scenes/shell/screen_fade.gd` (`over`), `game/scripts/levels/generation/chain_variants.gd` (`signature_poi`), `game/resources/chains/storm_family.tres`, `game/resources/hud_text.tres`.
- Drawing only: each peer reads its own screen and its own island; nothing is sent.
