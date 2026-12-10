# Design: travel-fade

## Shape

- `FadeTuning` (`game/scripts/ui/fade_tuning.gd`, `game/resources/fade_tuning.tres`): the times, the colours and the freeze-frame switch.
- `ScreenFade` (`game/scenes/shell/screen_fade.gd` and `.tscn`): a `CanvasLayer` on layer 8 (HUD 3, screens 5, run menu 9, host-lost 10) with a still (`Frozen`), a `ColorRect` (`Shade`) and two labels. It has four phases (IDLE, OUT, HOLD, IN) and is stepped by `advance(delta)`, which `_process` calls; tests call it directly. It processes while the tree is paused.
  - `cover(colour)`: the whole threshold by itself. Asked again while one runs it joins it (a crossing's end, then the island, then perhaps the ending are one fade; the colour is the last one asked).
  - `set_line(header, text)`: the loading line, taken only by a `cover` that has not begun to clear.
  - `fade_out(colour, seconds)`, `fade_in(seconds)`, `is_busy()`, `is_opaque()`: the caller-held fade for later features. `release()` clears a held fade when the run under it goes.
  - `skip()`: a press. Only a `cover` can be skipped; a held fade belongs to its caller.
  - `ending_colour(landed)`: white, soft with Reducir destellos, or black.
  - Signals `covered`, `cleared`, `timed_out`. The shell connects none of them.
- `GameShell` owns one `ScreenFade` for its whole life and calls it from the places where the cut already happened: `_on_route_started` (own launch), `_on_crossing_ended` (own crossing), `_on_island_loaded`, `_check_run_over` (after the summary is collected), and `_on_libreta_line` (the keeper's `line_written`). `_end_run` releases a held fade. `_process` snaps the tint while the fade is opaque.
- `DayNightTint.snap()` and `shown_tint()`: the phase the sky is in when snapped is drawn at its own colour, with no blend from the phase before, until that phase ends.

## Decisions

1. **The fade follows the cut; it never leads it.** The brief's rule is that the host waits for nobody's fade, and a client hears of a travel only when the island is already loading. So the fade cannot start before the change. It starts in the same call that made the change and covers the new picture from alpha 0.
2. **A still of the last frame.** Because of decision 1, a plain fade out would show the new island under a darkening shade. `ScreenFade` therefore grabs the last frame drawn (the root viewport's texture) when it leaves IDLE and shows it under the shade until the screen is covered. This is one texture read-back per threshold. It is skipped on the headless display and can be turned off in the data (`freeze_frame`). It was seen drawn once with the "Nítido" filter on a software renderer; "Suave" was not (tasks 4.2).
3. **One long frame moves the fade one step.** The frame that builds an island is long; `advance` moves the fade at most `max_step_s` (0.1 s) per frame so the fade out is not swallowed. The safety time counts the whole frame.
4. **The safety time is the fade's own.** It counts from the moment the screen stopped being clear, in `advance`, and no `cover` starts it anew, so covers asked over and over still clear. Only `fade_out` starts it anew: a feature that means to hold the screen longer than 5 s (sleep) must keep asking, and one that crashes or forgets leaves the screen clear 5 s later.
5. **The line comes from the keeper's signal.** `LibretaKeeper.line_written` already fires when an island's line is written, after the shell's own `island_loaded` handler (the shell connects first). The shell passes an island's line to the fade and ignores a note about someone met (first-voices), which is written in play.
6. **The ending's colour is this peer's.** `RunSummary.ending` is true only when the party landed and this peer's player lived to write the line on land; a dead teammate's screen fades to black while the survivors' fades to white.
7. **Reducir destellos softens the white only.** A full-screen white frame is the one thing here that setting is about. The fades themselves are slow (0.4 s) and stay.
8. **No blend behind a fade.** The study cut "Blend per phase" and moved this one rule into the fade. The sky's tint is a function of the clock, so the snap lives in the drawing node: while the fade is opaque the shell calls `tint.snap()` every frame. Travel seldom meets a phase change; a night skipped by sleeping always will.
9. **Under the run menu.** The fade is on layer 8 so "Abandonar" and Ajustes stay reachable over it.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources. No code, data table, number or text is copied from any game.

- **Don't Starve Together** (through `docs/REFERENCE_DST.md` and the project's DST study; wiki pages named, ideas in our own words):
  - *World Generation Screen* (`docs/REFERENCE_DST.md`, "Loading-screen lines"): while the world builds, the player reads lines. Borrowed: something to read on the covered screen. Changed: ours is the player's own libreta line for the island, not a pool of tips or mock progress messages; a tips pool is left for later.
  - *Sleeping* and tent or bedroll use (the study's "Sleep fade" row): the screen dims while a night is skipped. Borrowed: one fade layer other features drive, which is why `fade_out` and `fade_in` are public. Not built here: sleeping itself.
  - The screen fade on travel between worlds and on death (the study's "Fade to black around travel" row): a short fade out, the change made in the dark, a slower fade in. Borrowed: the threshold and the colour as the ending's first word (white for land, black otherwise). Rejected: building the island in the dark, because our host never waits for a peer's picture; the study's 0.6 s and 1 s are replaced by the brief's 0.4 s each way.
- **Shattered Pixel Dungeon**: the project documents record that it changes depth through a separate loading scene that fades in and out with a short text. Borrowed in spirit only (a line on the dark screen). Its source was not read.
- **Brogue CE, DCSS**: both change level at once with a message in the log; nothing borrowed. Checking their sources is an open task (tasks 4.3).

## Risks

- The player is live under the fade for up to 2.3 s on arrival. Any press skips it; if testers still lose time to it, shorten `line_hold_s`.
- The still is the root viewport's picture, HUD included; with the "Suave" filter it is at window resolution. If it looks wrong on a real display, set `freeze_frame = false` (the fade then darkens the new picture).
- `game_shell.gd` and `day_night_tint.gd` are shared files; the edits are additive lines only.
