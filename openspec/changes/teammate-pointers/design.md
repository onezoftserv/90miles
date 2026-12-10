# Design: teammate-pointers

## Shape

- `TeammatePointers` (`game/scenes/ui/teammate_pointers.gd`, a `Control` in `run_hud.tscn` right after `SiteArrow`): `tick(delta)` once per HUD refresh works out the marks; `_draw` draws them. `pointers()` and `pointer_of(peer)` expose them to tests.
- `TeammatePointerTuning` (`game/scripts/ui/teammate_pointer_tuning.gd`, values in `game/resources/teammate_pointer_tuning.tres`).
- `RunHud`: sets `session`, `local_peer`, `to_hud = world_to_hud`, `avoid = pointer_avoid_rects` (the panels plus the raft-site arrow's rect while it shows), `held` as for the raft-site arrow, and ticks it after the raft-site arrow so that arrow's place is known.

## Decisions

- **D1. The raft-site arrow's geometry, shared.** `SiteArrow.place`, `octant_of`, `FRAME`, `VIEW`, `DIRECTIONS` and `ARROW_SIZE` are used as they are, so both kinds of arrow sit in the same band and turn only by quarter turns. `SiteArrow` itself is not changed.
- **D2. Targets.** Every peer of the session but the local one, whose player is alive, has not left the island and is drawn. Downed first, then by peer id, so the downed get the true place when two collide.
- **D3. Getting clear.** `clear_place(rect, blocked, step, tries)`: the rect itself, else steps 0, +1, −1, +2, −2… along the edge it sits on (down a side edge, across the top or bottom), kept inside the frame, the first that touches nothing; else no pointer. Each placed arrow and name joins `blocked` for the next.
- **D4. Emphasis.** Tint by multiplying the kit's yellow arrow: (0.42, 0.78, 1.0) gives the palette's health green, (0.87, 0.36, 1.0) a red next to the alert red. Downed blinks between the red tint and plain yellow at `blink_hz` (3, the slowest that reads as urgent and within the usual three-flashes-a-second limit); `HurtCues.reduce_flashes` makes it steady red.
- **D5. The name.** At most `name_glyphs` glyphs, 8 px HUD font, alert red over the dark outline, on the arrow's inner side with `name_gap_px` between, clamped to the frame; left out where it would touch a window, the raft-site arrow or another pointer.
- **D6. Drawing only.** It reads `global_transform_with_canvas`, `SurvivalMeters.downed` and `dead`, the roster's names and `CoopSession.has_left`. Nothing is sent, stored or simulated; a client's pointers come from the interpolated positions it already draws.

## Reference games

`reference/` is not cloned in this checkout, so nothing here was read from the three roguelikes' sources. No code, data table, number or art is copied from any game.

- **Don't Starve Together** (from the project's own study, row "Pointers to teammates off screen"; the wiki was not opened for this change, so no wiki page is named beyond the two `docs/REFERENCE_DST.md` already uses; in our own words):
  - The study's row: other players who are off screen are marked at the edge of the view, in their own colour, fading with distance, and standing out when they are down. Borrowed: one mark per teammate at the edge pointing their way, and the fallen one made to stand out (ours is red, blinking and named). Rejected: a per-player colour (the look slot's colour is a 2 px chip elsewhere and too small a signal on a 9×9 arrow; green against the raft site's yellow is the distinction that matters), fading with distance and a distance cut-off (our islands are small; every teammate on the island is pointed at), and any of its art.
  - *Telltale Heart* and *Health* (wiki pages named in `docs/REFERENCE_DST.md`, on reviving): a fallen player needs the others to come to them, which is why the downed pointer is the one that must never be lost; it is placed first and slides rather than hides.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: single-player and turn-based, with the whole level on a map; the project's documents record no off-screen ally indicator in them and the sources are not here to check. Nothing is borrowed or rejected (tasks.md 4.2 keeps the check open, for allies and for how their HUDs flag an ally in danger).
- **Our own `hud-clarity` raft-site arrow** is the direct model: frame band, eight directions, kit icons, the `avoid` callable, the hide rules and the test shape.

## Risks

- Four players spread on one edge with the raft-site arrow there too is five marks; sliding keeps them apart but the edge gets busy.
- The red tint is a multiply of yellow, so it is close to, not exactly, the palette's alert red. An own red icon in the kit would fix it (art task).
