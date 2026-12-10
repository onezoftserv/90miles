# Design: body-tells

## Shape

- `BodyTellTuning` (`game/scripts/art/body_tell_tuning.gd`, values in `game/resources/body_tell_tuning.tres`, loaded lazily by `standard()`): every number of the four tells, and `haze_step(heat, sunstroke_at)`.
- **Meter idles.** `NeedTell` (`game/scripts/art/need_tell.gd`): `worst(meters, tuning)` picks the need; `observe(meters, delta)` adds the hold. `NeedTellMark` (`game/scenes/art/need_tell_mark.gd`, a `Node2D` in group `art_view`, made by `PlayerLook`): `mark_rects()` are the marks, `sink_px()` how far the sprite is drawn lower. `PlayerLook.step` feeds it only in the STANDING pose.
- **Death moment.** `PlayerLook`: `_step_fall` starts a fall when a body it saw upright becomes DOWNED or DEAD; `falling()`, `fall_angle()` and `held_still()` expose it. While falling the standing frame turns over the feet toward the last side faced; then the lying frame holds still for `hold_s`. `MixDuck` (`game/scripts/audio/mix_duck.gd`) lowers the two buses `AudioBuses` makes for `AudioManager` (Efectos, Ambiente), never Master. `BodyTells` (`game/scenes/ui/body_tells.gd`, a full-rect `Control` RunHud adds at index 0) watches every body's state by instance id, starts the duck, starts the cue (`TeammatePointers.emphasise(peer, seconds, scale)` and its own chevron for a teammate in view) and holds the local view (`holds_view()`, asked by `RunHud.refresh_watching`).
- **Heat haze.** `HeatHaze` (`game/scenes/ui/heat_haze.gd` and `.gdshader`), a child of `BodyTells`, stepped with the meters the meters window shows (so a spectator sees the watched teammate's haze).
- **Leak drip.** `LeakMarks` (`game/scripts/art/leak_marks.gd`) draws the drop. `CrossingHazards.leak_marks()` places one over each open leak, drawn on the existing `Spurts` child. `CrossingHud.open_leaks()` counts the viewer's vessel's leaks; `BodyTells` asks the raft chip's `sea_source` for it by name and draws the row right of the chip.

## Decisions

- **D1. One need, the worst.** Each need's depth is how far its meter is past its own line, as a share of the way to the end (Calor against the sunstroke level). The deepest shows; ties go Sed, Calor, Hambre, Energía, Ánimo. A swap between two needs waits out `need_hold_s`; a need that is met goes at once.
- **D2. Marks, not frames.** Rects in the HUD's cream on its dark outline, placed from `BodyLook.head_y()`, shifted 2 px toward the front on a side-facing figure. They move at most 3 beats a second (the fan) and are motion, not flashes, so "Reducir destellos" does not change them.
- **D3. Standing only.** The tell is an idle pose: a body that walks, crouches, swims, is downed, on a last stand or dead shows none, and the sprite's offset is the pose's own again.
- **D4. The fall needs a body seen upright.** A body first seen lying (a late joiner, a rejoin), one that goes down while swimming and one being dragged do not fall. Downed to dead does not fall again; it still starts a second moment in the mix.
- **D5. The duck is on the two play buses.** Master is the player's volume setting and is not touched. `BodyTells._exit_tree` clears the duck, because buses outlive a run.
- **D6. The cue goes through the pointers.** Off screen the pointer already blinks red with the name; the cue only makes it larger for `cue_s`, at a whole multiple of its size, keeping its rect. In view the pointers draw nothing by their own rule, so `BodyTells` draws a chevron over the body. The cue ends when the teammate stands, dies or the time runs out.
- **D7. The view's hold.** `holds_view()` looks at the bodies first, so the frame of the death already holds even though RunHud refreshes before `BodyTells` processes. Only a death seen happening holds; a rejoiner whose body died while away watches at once, as before.
- **D8. The haze never reads the screen.** It is an alpha wash; its "shimmer" is the inner edge moving by `shimmer_px` on a slow sine. It sits at index 0 of the HUD layer, under the meters window's blur and the Ánimo veil, and the two never share a uniform or a buffer.
- **D9. The same drop twice.** The deck's drop and the chip's drops are one glyph in one colour, so the count by the chip reads as "that many of those".

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources for this change. No code, data table, number, text or art is taken from any game.

- **Don't Starve Together** (through the project's own study, rows "Meter idles", "Death moment", "Heat haze steps", "Leak drip", and `docs/REFERENCE_DST.md`; the wiki was not opened for this change; in our own words):
  - *Hunger*, *Sanity* (pages named in `docs/REFERENCE_DST.md`): a character's state shows in how they stand, so a teammate can read it without a HUD. Borrowed: an idle pose per worst need. Rejected: any of its animations or their look; ours are five marks over our own frame.
  - *Death/DST*, *Ghost Characters*: death is given a held beat before the player moves on. Borrowed: a fall, a still hold and a muffled mix, then the existing spectating or summary. Rejected: draining the colour (the Ánimo veil owns desaturation here), the ghost form, and any text.
  - *Overheating*: a screen-edge warning comes before heat does damage. Borrowed: an edge effect that steps up before sunstroke. Rejected: its thresholds (ours are shares of our own sunstroke level, in data) and a warning sound.
  - *Leak*: an open leak is a visible thing on the boat that somebody must go to. Borrowed: making each open leak and their number readable at a glance. Rejected: nothing else; the leak rules are the existing `crossing` ones.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: single-player and turn-based; hunger and status are words and icons on the HUD and death is a message and a screen. The sources are not here to check for a body-language equivalent, so nothing is borrowed or rejected (tasks.md 5.2 keeps the check open).
- **Our own changes**: `teammate-pointers` (the pointer the cue emphasises), `damage-feedback` (`HurtCues.reduce_flashes`, the edge-band shader's stepped look), `animo-tiers` (the veil this haze stays clear of), `art-crossing-hazards` (the leak's jet the drop sits over), `meter-voices` (the spoken lines at 50 and 25; the idle poses start lower, at 35, so the line comes first and the pose stays).

## Risks

- The marks are cream on every look; on a pale shirt the belly mark leans on its outline.
- The fall turns pixel art by angles that are not quarter turns for 0.35 s.
- The 1.5 s view hold delays the "Mirando a:" line by that long after a co-op death.
- Four players all thirsty show four hands at four throats; that is the point, but it has not been seen in play.
