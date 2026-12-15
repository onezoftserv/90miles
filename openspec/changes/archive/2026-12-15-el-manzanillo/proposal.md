# Proposal: el-manzanillo

## Why

`docs/BESTIARY.md` has the manchineel as a tree ("Standing under it in rain: burning 10 s"). Its fruit is built (`manzanillo`, "fruta verde" since `fruta-roja`, thirst ×2 since `efecto-entero`) but the tree is not, so the most dangerous tree in the Caribbean is only a bad snack. A tree that is good shade in the sun and a trap in the squall makes the rain a choice of where to stand.

## What changes

- `GasCloud` (la-plaga) also starts its APPLY_STATUS `aura_effects` on every player inside it, each tick, when the effect's own conditions hold.
- **Manchineel tree** (`manzanillo_arbol`, an ENVIRONMENT creature): grows on the brush (SCRUB) of half the coast cays and reefs, one per island, once at landing, and stays. Radius 1.5 tiles. In a squall (`WEATHER_IS squall`) its sap burns whoever stands under it: Quemao (the guao's burn) for 10 s from the last moment under it, 5 health over that time, which aloe cures. Dry, it does nothing. No health, nothing to swing at.
- Own 32×32 art (leafy tree, green apples, sap drops in the bite frames), an album note in both languages.

## Capabilities

### Modified
- `creatures-ai`: "A tree whose sap burns in the rain".

## Impact

`scripts/ai/gas_cloud.gd`, `resources/creatures/manzanillo_arbol.tres`, `resources/apuntes.tres`, creature art files, `tools/art/creature_sheets.json`, `tools/art/test_creatures.py`. No sync change: the tree is a creature and the burn a host-side status, synced as all are.
