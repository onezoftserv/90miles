# Proposal: palmas-al-viento

## Why

`el-alisio` brought the trade wind (`brisa`) up some reef mornings and after every squall, and left two things for later (its tasks 5.2): "a light wind loop on the island while the trade wind blows (`el-ambiente`'s bank), and the palms leaning (`Tell.PALMS_LEAN`)". Today the brisa's only signs on an island are the HUD window's "Brisa" and its description ("Las matas se inclinan y una vela coge viento"). The bushes it says lean stand still, and the island sounds exactly as it does in calm. `brisa.tres` has carried `tell = PALMS_LEAN` since the data model, and nothing reads it. A wind that opens the tarp sail's window should show and sound like wind, so a player who never opens the HUD still notices it.

## What Changes

- **Palms lean in the brisa** (`StructureLook`, new `PalmWind`). While the sky's current weather tells `PALMS_LEAN` (or a warned one does), every palm's crown leans downwind, the trunk base staying put, and sways a little around the lean. The wind side comes from the weather's own data (`wind_push`, else `unsteered_drift`, else east), so the brisa's palms lean east, the way it pushes an unsteered raft. The lean eases in over the wind's first seconds and out over its last ones. The coconuts and the gull nest lean with the crown, and a gull perched on a leaning palm stays on its nest. With "Reducir destellos" on, the palms lean but do not sway. Every number is in `art_tuning.tres`.
- **A soft wind on the island** (`RunAmbience`, `SoundBank`). On an island, while the current weather is one of the bank's `breeze_weathers` (the brisa), the wind loop plays at `wind_breeze` (0.35), under the crossing's 0.6 and the squall's 1.0. At sea and in a squall nothing changes.

## Capabilities

### Modified Capabilities
- `art-pass`: ADDED "Palms lean in the trade wind".
- `audio`: ADDED "The trade wind blows on the island".

## Solo

Nothing here needs a teammate: one offline player is the host, the sky is theirs, and they see and hear the same as any peer. `test_palmas_al_viento_solo.gd` plays the brisa on an island through the real shell with exactly 1 player, offline: the palms lean east and the wind plays, then both stop when calm returns.

## Impact

- Code: `scripts/art/palm_wind.gd` (new, pure), `scenes/art/structure_look.gd` (palm sprites skewed, `nest_point` follows the crown), `scenes/creatures/creature_look.gd` (a perched gull's feet follow the crown), `scripts/audio/run_ambience.gd` and `scripts/audio/run_sounds.gd` (the breeze level), `scripts/art/art_tuning.gd` and `scripts/audio/sound_bank.gd` (fields).
- Data: four palm numbers in `resources/art_tuning.tres`; `breeze_weathers` and `wind_breeze` in `resources/sound_bank.tres`. No new art or sound file: the wind loop is the one the crossing plays.
- Art and sound only: no rule, meter, route or message changes. Each peer draws and plays from its own copy of the shared sky, which the host already sends, so nothing new is synced.
- Tests: `test_palmas_al_viento.gd` (the pure rules, the looks, the gull, the ambience levels) and `test_palmas_al_viento_solo.gd` (1 player, offline, through the shell).

## Out of scope

- Palms bending in a squall. The squall has its own tell (the horizon line), rain and darker sky, and its gusts already shake coconuts loose; a squall lean would need data of its own.
- Other plants (mangrove, bushes, grass) and sea or flag animation in the wind.
- A wind sound of its own: the brisa uses the crossing's wind loop, softer.
- Winds with other headings: `el-alisio` keeps the brisa's one heading (its `unsteered_drift`, east).
