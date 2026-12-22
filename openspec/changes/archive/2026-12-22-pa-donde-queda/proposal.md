# pa-donde-queda: the landing line says which way

## Why

The lighthouse cay played as one whole stay (2026-12-22, lived in and dark), then the landing of every later island measured over run seeds 1 to 20: how far the place the player speaks of lies from where they stand, against what the picture shows (19 tiles to a side, 11 up and down).

- The dark lighthouse says "Esa casa 'tá a oscuras... Aquí no queda nadie." The house is out of the picture on 19 of 20 seeds.
- The blue hole says "Mira eso: un hoyo azul en el medio del cayo." It is out of the picture on 18 of 20, up to 99 tiles away.
- The quarry says "Por ahí tiene que haber agua." Out of the picture on 20 of 20, and no way named.
- The lived-in lighthouse and the storm cay's family house are out of the picture on 19 and 20 of 20, and nobody says a word. The family's house is the one roof that rides out a hurricane that is two and a half minutes away.

So a first-time player hears of a thing they cannot see, looks round for it, and walks off to any side. `el-parte-del-ciclon` gave the hotel's line a way to name; this change gives it to the rest.

## What Changes

- The dark lighthouse's, the quarry's and the blue hole's lines name the way to the place they speak of, and none says "look at that" of what is not there to look at.
- The lived-in lighthouse and the family's storm cay have a landing line: somebody lives in the keeper's house, and there is a house with people that takes a hurricane (after the storm's own warning).
- The way is one of eight, not four: with four, walking the way that was named missed the place on 25 of 120 landings; with eight, on 6, all of them blue holes at the far end of a long reef.

## Capabilities

### New Requirements

- `ui-shell`: "The way to the place".

### Modified Requirements

- `ui-shell`: "Telling a chain variant" (the lines; the standard lighthouse has one).
- `island-generation`: "The quarry" (its line).

## Impact

- `game/scenes/ui/variant_watch.gd` (`heading_key`), `game/resources/hud_text.tres` (four words), the landing lines of `lighthouse_caridad`, `storm_family`, `rock_colony` and `reef_traps`.
- Words only: no island generates differently and nothing is sent.
