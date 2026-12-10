# Proposal: animo-tiers

## Why

Ánimo (morale) falls and nothing shows it. `SurvivalMeters.hallucinating` has been derived on the host and synced since the meters shipped, and no script reads it. The beach mushroom's "hallucinations" effect is in its data and is never applied (`APPLY_STATUS` is skipped by `EffectApplier`), so the item's coin flip has only one side. The DST study doc lists this as wave 1 ("Bajón tiers and Los aparecidos", with "Forced visions" merged in) and two later ideas wait on it (Ánimo auras, Fe en la orilla).

## What Changes

- **Three Ánimo tiers with hysteresis, as data** (`game/resources/animo_tuning.tres`): *Entero* (rest), *Bajón* (entered below 50, left at 55) and *Hundío* (entered below 20, left at 25). The gap keeps a tier from flickering on its line. The tier is derived on every peer from the morale that peer already has; nothing new is synced.
- **What a tier does.** Bajón: the Ánimo row's label reads "Bajón" and the screen loses about a third of its colour, slowly. Hundío: the label reads "Hundío", the colour goes further and the screen's edges darken, the player sees los aparecidos, and energy drains 0.1 per second down to a floor of 25 (never under it, so it never empties energy by itself).
- **Los aparecidos.** While a player's `hallucinating` flag is on, their own client draws one phantom at a time: a pale figure standing at the edge of the view (a dark shape if that spot is water), the raft-site arrow flickering toward nowhere, or a patrol chip's outline on the horizon band. They are picked from the run seed, the player's peer id and the clock, so a test pins them; they are never sent and the simulation never reads them. A figure fades when its few seconds are up, when the player walks to within 72 px of it, or when the flag goes off.
- **Forced visions.** The beach mushroom (40 %, its own 120 s), the second swig of rum inside two minutes (60 s) and the moment sunstroke starts (60 s) turn the same flag on at any Ánimo, through the `HALLUCINATING` status, which already syncs. A cure for that status ends them.
- **Co-op tell.** Teammates see three small dots drifting over a player who is seeing things. They never see the phantoms.
- **`hallucinating` changes meaning**: it was "morale below 20"; it is now "the lowest tier (below 20 until back at 25) or forced visions". One existing scenario moves ("A fire ends the hallucinations": one fire takes 15 to 20, which is now still inside the band).

## Solo

Every rule here is one player's own. A lone offline player enters and leaves the tiers, pays the Hundío energy drain, sees the phantoms and recovers by the means that already raise Ánimo alone: a lit fire (+5 each, and it stops the night drain), a found text (+10), a song, tobacco or rum. The co-op-only piece is the mark over a teammate, which a solo run has nobody to show to; the solo player's own cue is the Ánimo row's label and the veil. Tests: `test_animo_solo.gd` runs with exactly 1 player, offline.

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Bajón | below 50, leaves at 55; colour −35 %, edge 15 % | `animo_tuning.tres` tier `bajon` |
| Hundío | below 20, leaves at 25; colour −70 %, edge 40 %; energy −0.1/s to a floor of 25 | tier `hundio` |
| Forced visions | 60 s (mushroom 120 s from its own effect) | `forced_vision_s`, `hongo_playa.tres` |
| Rum | 2 swigs within 120 s | `rum.tres` effect `count`, `dose_window_s` |
| Phantom schedule | 8 s slots, 60 % hold one; 60 % figure, 20 % arrow, 20 % chip | `slot_s`, `appear_chance`, `*_weight` |
| Figure | 3 to 6 s, at the view's edge, dispelled within 72 px | `world_s`, `edge_half_px`, `dispel_px` |

## Calls made without the owner (review after playing)

1. The Hundío cost is an energy drain with a floor, not slower crafting: it fits the meters model with no change to crafting, and the floor keeps a swimmer from being emptied by morale alone.
2. Walking up to a figure dispels it but gives no Ánimo. A reward would need the client to tell the host about something only the client drew, and the host must not trust that.
3. `APPLY_STATUS` is built for `HALLUCINATING` only; poison, bleeding from oysters and the rest are still skipped. The mushroom's two effects share a roll group in the data; roll groups are still not rolled, so the +10 hunger always applies and the visions roll their own 40 %.
4. Sunstroke forces visions only at the moment it starts, not for as long as it lasts.
5. No sound: no cue was added.
