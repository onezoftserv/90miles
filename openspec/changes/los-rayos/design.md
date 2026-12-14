# Design: los-rayos

## Context

See proposal.md for why. What the game already has that this change leans on:

- The storm key (`el-ciclon`) warns its hurricane at the landing (`HurricaneKeeper`, a session child at the same path on every peer): it comes in 150 s later, blows 240 s, and every peer reads it from the synced sky (`pending`, `pending_in_s`, `current`, `current_left_s`). A squall is warned 60 s ahead the same way.
- Who is out in a storm is already one rule: `StormExposure.exposed(terrain, cell, body.storm_out_in_it())`. A body is out in it when it stands on the island, on its feet, nobody's captive and not taken. It is exposed when its cell shelters nobody: no roof, no dry pit (`GridTerrain.is_sheltered`).
- The host simulates every player from the `MoveIntent` its peer sends, so the host knows each body's `intent.crouch`; crouching in water is a dive.
- `WeatherData` has a HAZARD kind, a DURING_STATE trigger (`requires_weather_ids`, `chance`, `chance_scope`), the hazard STRIKE_TALLEST, `hazard_damage`, `hazard_interval_s` and the tell WARNING_MARKER. No script reads any of them. `WeatherCycle` only rolls PHASE_ROLL states and breaks PRESSURE ones, so a DURING_STATE weather in the folder is known to the sky but never becomes its weather.
- A one-off harm is `SurvivalMeters.harm(amount, cause)` (the cliff fall). A cause needs a `DeathCause` id, a label and lines in `death_one_liners.tres`.
- The casuarina grove (`casuarinas`) is a guaranteed standing POI on every storm key (`layout.poi_cells`), drawn tall (two rows behind its anchor). The storm key has no palms and no creatures.
- `NightDarkness` is a CanvasLayer at layer 1, above the world and below the run's HUD (3); the hurricane makes the island as dark as night. `KeyWestGlow` already draws at layer 2. `HurtCues.reduce_flashes` carries "Reducir destellos".
- `RunSounds` already plays thunder now and then while a squall blows. The sound bank has `thunder` and a far level (`thunder_far_db`).
- `VariantWatch` (run HUD) shows how a line is said to this peer only: a bubble over its own player, or the notice row when it cannot speak.
- Host keepers with their own dice seed them per island from the run seed at their first roll, `hash([run_seed, journey_index, SALT])` (`CocoDrops`). Tests set their own seed and a `seeded` flag.

## Goals / Non-Goals

**Goals:**
- Lightning on the storm key that is told before it hurts, can always be dodged, and is the same on every peer and for 1 player offline.
- The first reader of the weather hazard fields, so another lightning (or widening this one to more chain families) is a data edit.
- The storm key's bands held, measured with lightning and without.

**Non-Goals:**
- Lightning at sea and the raft's mast. At sea a squall already makes the crew furl the sail ("furl it before the blow or the wind takes it"); a strike on the mast would be a crossing change of its own.
- Lightning on other chains. Their bands are not this thread's, and a squall there would change every island.
- Fires lit by a strike, a lightning rod to craft, insulating gear.
- A strike that conducts along water.

## Reference games

- **Don't Starve Together**, wiki "Rain/DST" and "Lightning" (and our notes in `docs/REFERENCE_DST.md` "Lightning"): lightning only with heavy rain; a strike check every 30 to 80 s; a rod within about 10 tiles draws the strike, otherwise it lands near the player. **Borrowed:** lightning only in the storm's heavy part, and a tall thing near the player draws the bolt away from them (the grove plays the rod, within 3 tiles). **Rejected:** strikes that light fires (the hurricane puts every fire out and our fires do not spread), insulating clothing and the soaked player's double damage (one number, one counter: stay low).
- **Don't Starve: Shipwrecked**, wiki "Hurricane Season": the storm builds through stages, lightning closing in to its peak. **Borrowed:** the strikes begin 30 s before the storm comes in, while the party is still tying the raft and running for the house.
- **DCSS**, `cloud.cc` `_actor_apply_cloud` (`CLOUD_STORM`: "Rain always falls in a storm... But lightning, eh, it's a tossup"; full electric resistance is immune, `_actor_cloud_immune`). **Borrowed:** lightning lives inside the storm and nowhere else. **Rejected:** a hidden coin flip every turn (each of our strikes is marked first) and resistances.
- **Shattered Pixel Dungeon**, `levels/traps/StormTrap.java` `activate()`: seeds `Electricity` over every cell within 2 of the trap. **Borrowed:** a strike hurts everyone close to its spot, not only the player it was aimed at (a splash of a tile). **Rejected:** a field that lingers and paralyses, and its spread along water (`actors/blobs/Electricity.java` `evolve`).
- **Brogue CE**, `Globals.c`, the staff of lightning (`BOLT_LIGHTNING`: arcs through every creature in a line). **Rejected:** a bolt that chains through bodies is a weapon. A storm's strike falls on one spot.

## Decisions

### D1. Lightning is a weather in data, read by its own keeper

`weather/rayos.tres` is a `WeatherData`: kind HAZARD, context ISLAND, trigger DURING_STATE, `requires_weather_ids` [huracan, squall], `chain_families` [STORM], `chance` 1 per parent state, hazard STRIKE_TALLEST, `hazard_damage` 20, `hazard_interval_s` 12, tell WARNING_MARKER and `warning_lead_s` 1.5, the strike's own tell. Its name and description ("Rayos" / "Lightning") and hint ("Agáchate y aléjate de las casuarinas." / "Get down and keep away from the casuarinas.") are what the weather data holds for any weather. The sky never makes it its weather (see Context: the cycle starts only PHASE_ROLL and PRESSURE states by itself).

*Alternatives.* A creature with a body, as the hurricane's boss proxy is: rejected, lightning has no body, no album page and no note. A tuning file alone: rejected, the data model already holds these fields for lightning, and reading them keeps "a new weather is one file".

### D2. The numbers the weather does not hold

`LightningTuning` (`res://resources/lightning_tuning.tres`, no defaults in the script, like `HurricaneTuning`): `lead_s` 30 (the strikes start while the parent storm is warned with this long left), `interval_spread` 0.25 (each gap is the interval times 0.75 to 1.25), `rod_reach_tiles` 3, `splash_tiles` 1, `show_clear_tiles` 6, `near_line_tiles` 6, the near-strike line (es, en, `line_s` 4), and the drawing: `bolt_s` 0.2, `flash_s` 0.1, `flash_alpha` 0.6, `crackle_step_s` 0.1, `thunder_near_tiles` 20.

### D3. The keeper

`LightningKeeper`, a session child at the same path on every peer, furnished by the island after the hurricane's keeper: one when any lightning weather in the catalog lists the island chain's family (today the storm key only). It reads the session's sky:

- *Active* while the current weather is one the lightning requires, or one is warned with `pending_in_s ≤ lead_s`.
- *Host:* while active, a gap counts down. At zero a strike is marked (D4) and the next gap is drawn. `warning_lead_s` after the mark the bolt falls (D5). A marked strike always falls, even if the storm ends in the meantime; no new strike is marked once it is no longer active.
- *Dice:* a `RandomNumberGenerator` seeded at the first gap from `hash([run_seed, journey_index, SALT])`, with integer draws only (`randi_range`: a gap in milliseconds, an index into a list). Tests set the seed and `seeded`.
- Each strike has a serial (1, 2, ... on the island). The serial seeds the bolt's jags on every peer (D7).

### D4. Where a strike is marked

On the host, at the mark:

1. *Exposed and standing:* every player for whom `StormExposure.exposed(terrain, cell, storm_out_in_it())` holds and who is not low (`intent.crouch`, or diving), in peer id order. One is picked with the dice.
2. *The tallest point near them:* the standing POIs whose data `draws_lightning` (`PoiData`, true for the casuarinas), at their anchor cell's centre. The nearest within `rod_reach_tiles` of the picked player takes the strike. Otherwise the strike is at the player's position.
3. *Nobody out:* a POI that draws lightning, picked with the dice; on an island with none, a land cell picked with the dice (up to 20 tries) at least `show_clear_tiles` from every player. When none is found, no strike that time.

### D5. The fall

`warning_lead_s` after the mark, the host strikes every player within `splash_tiles` of the spot who is exposed and not low: `meters.harm(hazard_damage, DeathCause.LIGHTNING)`. Health travels in the meters' sync. A downed body is never out in it, so it is never struck.

### D6. Telling every peer

Two RPCs on the keeper, from the host to every client, reliable: `receive_mark(point, serial)` and `receive_fall(point, serial)`. Each peer's keeper emits `marked(point, serial)` and `fell(point, serial)` for its drawing, its sound and its line. A joiner gets nothing old: a strike is over within 1.5 s. A client's crouch reaches the host in its `MoveIntent` like every step, so the host's check reads it. With 1 player offline nothing is sent: the host's own keeper emits the signals.

*Alternative.* Send only the mark and let each client fall it on its own clock: rejected, the damage is the host's anyway, and a fall sent by the host keeps a client's bolt on the same frame as its health drop.

### D7. Drawing

`LightningView`, made by the keeper on every peer that draws (not in headless tests unless asked):

- *Marks and bolts* on a CanvasLayer at layer 2 (above `NightDarkness`, below the HUD, like `KeyWestGlow`) that follows the viewport, so they are drawn in world space and never darkened by the storm or the night.
- *The crackle:* eight 1 px sparks on a ring of half a tile round the spot, white and pale yellow in turn, switching every `crackle_step_s`, for the whole tell.
- *The bolt:* a jagged line from the view's top edge down to the spot, in steps of 6 to 10 px with sideways offsets of 1 to 3 px drawn from a generator seeded by the island and the serial (the same jags on every peer), a 1 px white core with a pale yellow pixel either side; a burst of 3×3 then 5×5 pixels at the foot. For `bolt_s`. Jags are built from the foot up, so a bolt that falls above the view's top (somewhere off the top of this peer's screen) has no jags on the view and only its burst, off the view too, is drawn (the co-op test found the one-point line Godot refuses).
- *The flash:* a full-screen white `ColorRect` on a second layer 2 that does not follow the view, at `flash_alpha` fading to 0 over `flash_s`. With `HurtCues.reduce_flashes` it is not drawn.

Procedural pixel drawing, like `PatrolCone` and `LeakMarks`: a hand-drawn sheet was rejected because the bolt's length is the view's.

### D8. Thunder

On the fall each peer plays `thunder` at once: at full level when the spot is within `thunder_near_tiles` of the viewed player, at the bank's `thunder_far_db` otherwise. `RunSounds`' own squall thunder is unchanged. Sound never changes the simulation.

### D9. The near-strike line

`LightningWatch` on the run HUD, beside `VariantWatch`: it follows the keeper of the island this peer stands on (`LightningKeeper.of(session)`), and on the first `fell` within `near_line_tiles` of its own player on that island it says the tuning's line, as `VariantWatch` says the landing line (a bubble on this peer only, or the notice row when the player cannot speak). Once per island.

### D10. The cause

`DeathCause.LIGHTNING` (`lightning`), labelled "el rayo", in `FIXED`; two lines in `death_one_liners.tres` (the count in `test_death_lines.gd` goes from 35 to 37):
- "Se quedó paradito en el medio, como poste de la Empresa Eléctrica. Y le cayó lo que nunca llega: la corriente." / "Stood there in the open like a pole of the Empresa Eléctrica. And got what never arrives: the current."
- "Toda una vida de apagones, y la primera corriente que le llegó completa fue un rayo." / "A whole life of blackouts, and the first full current that ever reached them was a bolt of lightning."

### D11. What draws lightning

`PoiData.draws_lightning` (export, false by default); `pois/casuarinas.tres` sets it. Not the family's house (it is the shelter), not the raft (on the island it carries no stepped mast: the sail is a vessel upgrade used at sea), not palms (the storm key has none; when lightning reaches a chain with palms, they are a follow-up).

### D12. The run bot

Every policy but the novice crouches while a strike is marked within 2 tiles of its body (the splash and a margin), whatever it is doing, and gets up when it falls. Nothing else changes: it already shelters from the hurricane (`el-ciclon`). The table takes `--lightning=0` to keep the keeper from striking (`LightningKeeper.enabled`, a static the table sets and resets), so the bands compare the same seeds with and without lightning.

### D13. Bands

Frozen worktree, the first 40 run seeds, heading `storm_family+main` (both island 5 chains are offered on every run). Lanes: careful with lightning (L) against careful without (N), veteran L (`--meta=0`), no-still L (`--water=0`), four players L and N, novice L. Targets: careful 35 to 55%, veteran at most 65%, novice at most 15%. If L is out of band and N is not, tune only lightning's numbers (the interval, then the damage).

Measured 2026-12-14 (frozen tree at 57fbd1cc, seeds 1–40, four players on 1–20), wins:

| Lane | L (lightning) | N (`--lightning=0`) | Strikes marked | Bots struck |
|---|---|---|---|---|
| Careful (nothing carried) | 16/40 | 16/40 | 761 | 0 |
| Four players | 9/20 | 9/20 | 304 | 0 |
| Veteran (`--meta=0`) | 23/40 | | 952 | 0 |
| No still (`--water=0`) | 18/40 | | 771 | 0 |
| Novice | 0/20 | | 27 | 7 |

- The careful bot reached the storm key on 29 of the 40 seeds. With and without lightning every seed ended the same way (careful and four), and its losses are the storm key's old ones (careful: thirst 17, drowning 6, the boa 1). The careful bots crouched for 73 marked strikes within 2 tiles and were never struck.
- The novice, which never crouches, was struck 7 times and died to lightning on 2 seeds.
- Against the bands: careful 40% (35 to 55%), veteran 58% (at most 65%), novice 0% (at most 15%). Lightning costs an attentive player only pace and punishes one who stands in the open. No tune.

## Risks / Trade-offs

- [Crouching dodges every strike, so lightning could be toothless] → It costs pace: a crouch walks at 2 tiles a second against the walk's 4, into the hurricane's push of 1, so a player who crouches through the last 30 s of the warning reaches the house later. The bands show whether it bites.
- [`docs/REFERENCE_DST.md` asks for lightning "rare in solo"; a lone player out in the storm is the target of every strike] → The rate is the sky's, not a player's. Every strike is marked 1.5 s ahead and can be dodged in place by crouching, and strikes come 9 to 15 s apart.
- [The storm's dark hides the tell] → Marks and bolts draw above the darkness layer.
- [A full-screen flash is an accessibility problem] → "Reducir destellos" removes it; the bolt and the crackle stay.
- [A client's crouch pressed in the last moment may reach the host late] → The tell is 1.5 s, many times a round trip. The host's read is the truth, as for every step.
- [A strike in a test run on a seed where the bot is in the open changes test_run_bot outcomes] → `test_run_bot` seeds are checked again; the bot's crouch is part of the change.

## Migration Plan

None. A run in progress on another island is untouched; the storm key gets lightning from the next storm it warns.
