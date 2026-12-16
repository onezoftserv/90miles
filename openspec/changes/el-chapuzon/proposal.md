## Why

`docs/ISLANDS.md` §"Set pieces" lists set piece 14, "The patrol that stops": "Rodríguez's boat anchors offshore for a full day phase: his crew is swimming. Steal from the boat, or be seen." `CONTENT_MANIFEST.md` names its id `patrol_stops`. Nothing like it exists: the patrol boat only laps, alerts, docks its squad and chases. Rodríguez is written as a tired man who wants his shift to end quietly (CHARACTERS); a hot day when he lets his crew swim and dozes on the bow is that man, and the boat sitting still in sight of the island is a new kind of danger and a new chance: its gear is right there, three swimmers between it and the party.

## What Changes

- **The set piece** (`set_pieces/patrol_stops.tres`, "La lancha anclada"), on the islands whose patrol lands squads (as la-chalupa reads "Coast": the island's own family is sandbar, coast, mangrove, reef or rocky key), from island 2, on one stay in four (its own dice; never at run seed 0), once a run. Numbers in `chapuzon_tuning.tres`.
- **The anchor.** On a stay where it stands, the first time a boat of the island with a squad is on its lap by day before 14:00 (not alerting, no squad ashore, a player on the island, the run never anchored one), it drops anchor where it stands and stays until dusk (18:00), so "a full day phase" is the rest of that day. Every player on the island reads «¡La lancha de la guardia echó el ancla! La tripulación se tiró al agua y Rodríguez se acostó en la proa a coger sol.»
- **A boat at anchor** (guardacostas-stealth): a new patrol state, `ANCHORED` (appended), in sight and not alerting. It holds its place with its clock stopped (it resumes its lap where it stopped), sweeps nothing and keeps no water watch: its crew is in the water and its captain asleep. Smoke, noise, a seen launch or its crew's alarm wake it: the crew is back aboard at once and the boat answers as on its lap. A squall sends it to port as ever.
- **The crew in the water.** The boat's squad (three) swims in circles round it, 2 to 3 tiles out, each circle checked to lie on water. Each swimmer sees anyone within 3.5 tiles who is not hidden or under water: the swimmer shouts («¡Capitán, hay un individuo en el agua!»), the anchor is over and the boat goes after that player as after any spot (a swimmer in deep water is chased and hauled aboard; on land the squad lands). Diving is how a swimmer stays unseen; crouching in cover is how a player ashore does.
- **The theft.** A player at the surface by the boat's stern (within 1.5 tiles of it) holds *Registrar la lancha* 2 s: they take the boat's flare and a life vest (the piece's contents), the run flag `set_piece:patrol_stops:robada` is set and the stern offers nothing more. With no room for both, nothing is taken («No tienes dónde cargar lo de la lancha.»). The swimmers' sight still runs while they hold: the stern is safe only while the crew swims on the far side.
- **Dusk.** At 18:00 the crew climbs aboard and the boat weighs anchor («La tripulación subió a la lancha y levó el ancla. Se acabó el chapuzón.», or, robbed, «Rodríguez cuenta los chalecos... y le falta uno.»).
- **Every peer.** The anchor point, the crew's circles and the island-clock second they started reach every peer from the host (a joiner with its join state); each peer draws the swimmers from the shared clock, so nothing moves on the wire while they swim. The boat's state is synced as every patrol state. Only the host sees, takes and decides.
- **The look** (no new art): the swimmers are the squad's soldier looks (`GuardacostasArt.soldier_looks`) in the player's SWIM pose with the swimmer's ripple ring; the boat is its own hull, still, with no wake.
- **Solo:** everything works with one player: the anchor, the crew's sight, the dive, the theft and the chase.
- **The run bot** steps the keeper as it steps every island system; it is not taught to steal and notes the run's anchor.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "The patrol that stops" (where and how often, the moment), "Robbing the anchored boat" and "The anchor ends at dusk".
- `guardacostas-stealth`: ADDED "A boat at anchor" and "The crew in the water sees".
- `coop-networking`: ADDED "The patrol that stops on every peer".
- `art-pass`: ADDED "The crew in the water's look".

## Impact

- New: `scripts/world/chapuzon.gd` (`Chapuzon`, the keeper), `scripts/world/chapuzon_tuning.gd`, `scripts/world/chapuzon_view.gd` (`ChapuzonView`), `scripts/world/chapuzon_grab.gd` (`ChapuzonGrab`), `resources/chapuzon_tuning.tres`, `resources/set_pieces/patrol_stops.tres`; HUD lines and a prompt in `hud_text.tres`.
- Changed: `scripts/ai/patrol_route.gd` (`State.ANCHORED`, `anchor`, `weigh_anchor`, `crew_alarm`, the tick and the wake-ups), `scripts/audio/danger_music.gd`, `scripts/audio/patrol_swell.gd` (the new state), `scenes/levels/sandbar_island.gd` (furnish), `tests/helpers/run_bot.gd` (step the keeper, note the anchor).
- Tests: `test_el_chapuzon.gd`, `test_el_chapuzon_solo.gd`, `test_el_chapuzon_net.gd`; `test_item_sources` reads the piece's contents.
- Docs: `docs/ISLANDS.md` row 14, `docs/CONTENT_MANIFEST.md`, `TASKS.md`.
