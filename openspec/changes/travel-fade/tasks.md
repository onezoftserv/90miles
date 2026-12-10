# Tasks

Built on 2026-12-10 as one of eight parallel slices, without waiting for owner answers. The calls are in proposal.md "Calls made without the owner" and design.md "Decisions".

## 1. Data

- [x] 1.1 `FadeTuning` and `game/resources/fade_tuning.tres` (times, colours, freeze-frame). Verified by `test_screen_fade.gd`.

## 2. The fade

- [x] 2.1 `ScreenFade` scene and script: `cover`, `set_line`, `skip`, `fade_out`, `fade_in`, `is_busy`, `is_opaque`, `release`, `ending_colour`, the safety time, the one-step-per-long-frame rule, processing while paused. Verified by `test_screen_fade.gd`.
- [x] 2.2 The still of the last frame under the fade out (`freeze_frame`); nothing on the headless display.

## 3. The shell

- [x] 3.1 `GameShell.fade`; the hooks at the own launch, the own crossing's end, every island load and the run's end; the island's libreta line as the loading line; a held fade released with the run. Verified by `test_travel_fade_solo.gd` (exactly 1 player, offline).
- [x] 3.2 `DayNightTint.snap()` and `shown_tint()`; the shell snaps while the fade is opaque. Verified by `test_travel_fade_solo.gd`.
- [x] 3.3 The game under the fade is the same game: the same frame, cell, meters and clock with the screen clear, fading or stuck covered; the fade's script sends, awaits and pauses nothing; the shell awaits nothing of the fade. Verified by `test_travel_fade_solo.gd` and `test_screen_fade.gd`.

## 4. Open

- [ ] 4.1 The full suite on the merged branch (run by the session that merges the parallel slices).
- [x] 4.2 Seen once drawn (2026-12-10, software renderer under a virtual display, the "Nítido" filter, a scratch script outside the repo): the still of the old island under the fade out, the line centred on the black hold, the new island on the fade in.
- [ ] 4.2b Still to see on a real display: the "Suave" filter's still, and the white landing.
- [ ] 4.3 Host and client run before merging (CLAUDE.md "Co-op"): no net code changed, but each peer's fade on a real travel has only been run solo.
- [ ] 4.4 Read how the three roguelikes change level in `reference/` once cloned, and record it in design.md.
- [ ] 4.5 Owner, after playing: is 1.5 s on black right, should a launch fade at all, and is a real reduced-motion setting wanted?
