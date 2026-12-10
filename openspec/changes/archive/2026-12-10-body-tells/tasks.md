# Tasks

Built on 2026-12-10 in the shared wave checkout, without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `BodyTellTuning` and `game/resources/body_tell_tuning.tres`.

## 2. Meter idles

- [x] 2.1 `NeedTell` (worst need, the hold) and `NeedTellMark` (marks, sink); `PlayerLook` feeds them in the STANDING pose.
- [x] 2.2 Exactly 1 player, offline: the parched hand, five different mark sets, no need while walking. `test_body_tells.gd`.

## 3. Death moment

- [x] 3.1 `PlayerLook`: the fall and the still hold.
- [x] 3.2 `MixDuck` on the Efectos and Ambiente buses.
- [x] 3.3 `TeammatePointers.emphasise` / `emphasised`, `Mark.emphasised`, drawn larger.
- [x] 3.4 `BodyTells`: the watch, the cue and its chevron, the view's hold; `RunHud` makes it and asks `holds_view()`.
- [x] 3.5 Solo: fall, hold, duck and return, no cue. Two bodies: cue, emphasis, the cue's end, the view's hold. `test_body_tells.gd`.
- [x] 3.6 Host and client: the need and the moment on the client's screen. `test_body_tells_net.gd`.

## 4. Heat haze and leak drip

- [x] 4.1 `HeatHaze` and its shader; steps, easing, reduce flashes, sunstroke, a screen. `test_body_tells.gd`.
- [x] 4.2 `LeakMarks`, `CrossingHazards.leak_marks()`, `CrossingHud.open_leaks()`, the row by the raft chip. `test_body_tells.gd`.

## 5. Documents and after playing

- [ ] 5.1 `TASKS.md` line (reported to the lead; this wave does not edit it).
- [ ] 5.2 With `reference/` cloned: whether Shattered Pixel Dungeon, Brogue CE or DCSS show a need or a death on the body; record it in design.md.
- [ ] 5.3 Owner, after playing: are the marks readable on all four looks, is 35 the right line, is the haze too faint at step 1, is 1.5 s of held view right?
- [ ] 5.4 Art: real frames for the five needs per look, and a fall frame, to replace the marks and the turn.
- [ ] 5.5 Sound: a solemn cue for the moment in the sound bank.
