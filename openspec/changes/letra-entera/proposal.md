# Proposal: letra-entera

## Why

The harsh review of 2026-12-12 (main 8edb713) found the act-1 boss explained in lines that lose both ends. The crossing's line row is 320 px with `clip_text` and centred text, 40 glyphs of the 8 px font (`crossing_hud.gd`), and 11 of the cutter's lines are longer (`cutter_tuning.tres`: `warn_start` 97, `in_port` 81, `chase_hail` 72, the loudhailer 61-68, `called_*` 60-62, `lost` 53, `caught` 46, `spotted` 41). The one line that explains the beat as the crossing starts showed only its middle: what the beat is and where to paddle were cut. The Strait's opening is 157 glyphs; the stove's sea lines 47 and 63. The notice row (400 px, 50 glyphs) cut the 54-glyph raid line.

The same capture showed the island the party had left still talking at sea: its raid warning on the notice row, the patrol's call window pinned to the screen's edge, its horizon chip on the band (`raid_warning.gd`, `call_windows.gd`, `patrol_horizon.gd` read the island's creatures with no check of where the viewer is). Three texts on a crossing screen, two from an island already behind.

## What Changes

- **The crossing's line row shows a long line whole**: past 40 glyphs it breaks at spaces into two rows and the row grows to 20 px (under the drift gauge when there is one); a short line keeps the 10 px row. The words now follow their window when the drift gauge moves it (they stayed 4 px above it).
- **Every line the row can show fits two rows** (a data test reads the crossing text, the cutter, the Strait, the swell, the stern line, the overboard item, the bottle and the stove). Two lines are shortened to fit: the cutter's warning as the crossing starts ("Ojo: el guardacostas cuida la salida. Si alumbra: pa'l piso o pa'l lado oscuro.") and the English of its squall line.
- **The Strait's opening reads in two pages** of two rows, 4 s each (`line_s` 6 → 8).
- **The notice row shows a long line in two rows**, growing up one row so its bottom stays over the selected item's line; the row still reports the whole line.
- **The island's warnings stay on the island**: a player away from it (launched, at sea or waiting on the next shore, or a taken captive: `CoopSession.off_island`) gets no raid warning or raid line (one standing as they leave is dropped), no patrol or squad call window (those on show close), no horizon chip and no landing steps.
- Helpers: `HudStyle.wrap(text, glyphs)` and `HudStyle.ROW_PX`.

## Solo

Works with exactly 1 player, offline: the lone rider reads every crossing line whole and sees nothing of the island once launched. 1-player tests in `test_letra_entera.gd`.

## Capabilities

- Added: `crossing` (the line row shows a long line whole; the Strait's opening in pages), `inventory-hud` (a long notice in two rows), `ui-shell` (the island's warnings stay on the island).

## Impact

- `scripts/ui/hud_style.gd` (`wrap`, `ROW_PX`), `scenes/crossing/crossing_hud.gd` (`LINE_ROWS`, `line_glyphs`, `line_rows`, `line_rect`, `_place_line`), `scripts/crossing/estrecho_tuning.gd` (`opening_pages`, `opening_line`), `scenes/ui/hud_notice.gd` (`GLYPHS`, `ROWS_MAX`, `rows`, `rows_of`), `scenes/net/coop_session.gd` (`off_island`), `scenes/ui/raid_warning.gd`, `scenes/ui/call_windows.gd`, `scenes/ui/patrol_horizon.gd`, `scripts/audio/patrol_cues.gd`, `scenes/ui/run_hud.gd` (binds pass the local peer).
- Data: `cutter_tuning.tres` (`warn_start`, `in_port` English), `estrecho_tuning.tres` (`opening` in two pages, `line_s` 8).
- Network: none. Every peer decides from its own viewer and already-synced state.
