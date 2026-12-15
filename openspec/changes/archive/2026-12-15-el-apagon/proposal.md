# Proposal: el-apagon

## Why

`docs/ISLANDS.md` set piece 8, *El apagón*: "Lighthouse, resort. The generator/lamp dies at the worst moment; fix it in the dark with the crocodile or dogs around". The resort (`el-hotel`) has a generator shed whose generator never runs (its POI says "won't start even with a push"), and its feral dogs (`la-jauria`) keep out of a lamp's light, so a lit camp at night is the resort's safest place, and losing it the worst. `EffectData.Kind.LIGHTS_OUT` has been in the data model since it was written, interpreted by nothing. This change makes the generator a fitting that a fuel jug starts and that lights the hotel at night, and builds the apagón as a set piece on it. The lighthouse's lamp is the endings work's (Caridad's lamp halves the Gulf Stream) and stays as it is.

## What Changes

- **The generator.** A POI may name a generator (`PoiData.generator`, a `GeneratorData`): the resort's generator shed does. Every peer stands it on the shed's cell (`Generator_planta_electrica`). A player with a fuel jug holds interact 6 s to pour the jug in and start it: each use left in the jug is 75 s of running, so a full jug (4 uses) runs a whole night. Running, it can be stopped (its fuel kept) and started again with no jug while fuel is left; out of fuel it stops and needs another jug. While it runs at night, a light stands on the hotel's floor (6.5 tiles, the dogs and the raid's crabs keep 5 tiles off it, a patrol in sight makes out a player in it from 18 tiles), and every rule that reads a lit light reads it.
- **El apagón** (`set_pieces/el_apagon.tres`): on half the stays at the resort (its own dice; never at run seed 0), the first moment the generator runs at night and the island's pack sets out after a player, or else from midnight, it dies: the hotel goes dark on every screen and everyone on the island reads "¡Se fue la luz!". A player holds interact 10 s at the shed to fix it (a companion who mends divides it, as at the broken well), and it runs again on the fuel it had. Its one start effect is `LIGHTS_OUT`, now interpreted by the generator its piece anchors at.
- New data: `GeneratorData` (fuel item, seconds per use, hold times, the POI its light stands on, the light, the set piece that cuts it), `PoiData.generator`; `LightSpot.Source.FIXED` (appended) and the light keeper's fixed lights; the shed's description; HUD lines and prompts; the content check's new reports.
- Docs: `docs/ISLANDS.md` (set piece 8 built as, the resort's generator), `docs/ITEMS.md` (the jug's new use), `TASKS.md`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: the resort's generator as a POI fitting; el apagón.
- `crafting-inventory`: a fixed light (the generator's) among the lit lights.
- `coop-networking`: the generator on every peer.
- `content-data`: generator data and the set piece that cuts it.

## Impact

- Data: `pois/planta_electrica.tres` (its generator, its description), `set_pieces/el_apagon.tres` (new), `hud_text.tres`.
- Code: `GeneratorData` (new), `PoiData`, `EffectData` (LIGHTS_OUT's comment); `Generator` (new fitting), `PoiFittings`; `LightKeeper` and `LightSpot` (fixed lights); `ContentValidator`.
- Tests: data, the generator's fuel, start, stop, cut and fix on the host, the light; one player through the shell; host and clients and a joiner.
- No run-bot rule: the bot never starts the generator; paired resort runs stay equal.
