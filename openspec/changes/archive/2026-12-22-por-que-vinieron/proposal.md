## Why

The guard answers seven different mistakes (being seen, swimming, launching in view, smoke, noise, a flare, staying too long) and called the same two lines for all of them: "¡Atención! Tropas Guardafronteras" and "Ciudadano, se encuentra en zona de vigilancia". The cause was known on the host and shown to nobody, and the capture scene never said it either. A caught player could not tell their fire from their footsteps, so being caught read as bad luck.

## What Changes

- The boat's loudhailer names what it is answering.
- The act read at the capture says how the party was found.

## Impact

- Specs: `guardacostas-stealth`.
- Code: `patrol_route.gd`, `patrol_data.gd`, `creature.gd` (one synced number), `patrol_look.gd`, `capture_scene.gd`, `patrol_boat.tres`, `beat_la_captura.tres`. No trigger, range, time or outcome changes.
