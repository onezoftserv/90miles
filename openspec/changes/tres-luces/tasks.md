One pull request, right after `donde-caimos`.

## 0. Before starting

- [ ] 0.1 See whether v1 already moved the horizon's lights out from under the panels, and if it did, use the same room.

## 1. The rules

- [ ] 1.1 `EstrechoTuning`: `lights_s` 10, `lights_lead_s` 22, `lights_settle_s` 8, `lights_lane` 4, `lights_side_tiles` 2, `lights_words_after_s` 3, `lights_hints_s` 8. `EstrechoPass.built` puts `lights_s` in at the very end, after the last pass is placed and the fins made again, moving only the reef line's two rocks and the length; with the fisherman, none. One question, asked in one place: there are lights when the crossing is the last and its plan holds the cutter's last pass, so a plan made by hand in a test has none. `FalseShore.window` counts the length without them.
- [ ] 1.2 `ThreeLights` (`scripts/crossing/three_lights.gd`, on the crossing as `luces`), pure: `shown(crossing)`, `push(position, outward) -> int` (which light has the mark: ahead at first, a side's when paddles taken since the coast came up push outward at 2 tiles or more, ahead again under 2), `settle()`, `lane()`; one light alone, ahead, from the moment the run has a place and this vessel has not settled.
- [ ] 1.3 `Crossing.lane_of(beat)`: the beat's own lane, plus the settled light's for the reef line's two rocks. Every reader of `beat.lane` in `crossing.gd`, `crossing_course.gd`, `crossing_hits.gd`, `crossing_art.gd`, `sea_signs.gd` and the bot goes through it. `CrossingSteer` (`step` and `extrapolate`) and `CrossingCourse` go back to `luces.lane()` instead of 0. `CrossingDrift.mode_of` answers NONE from the moment the coast comes up, which reaches the sum, the clients' own estimate, the warning and its sound at once; `CrossingSail.pace` and `crossing_sights.gd` count the lights as they count a squall's window; `_swim` takes nothing for the first `lights_s` after the coast.
- [ ] 1.4 One int in `play_state()` and `apply_play()`: which light has the mark, and whether it is settled. The host sets the run's place when it settles, with somebody of the vessel alive; `_finish` keeps doing it for a vessel that had no lights.
- [ ] 1.5 Import, smoke and GUT pass. The numbers that change on purpose are in `test_el_estrecho.gd` (the length and the reef), `test_el_canal_68.gd` (150 without him) and `test_fe_en_la_orilla.gd` (how long the true shore stays); no other pinned time moves.

## 2. What is seen

- [ ] 2.1 `CoastView` (`scenes/crossing/coast_view.gd`): the strip, the three groups (their number and spacing are data of each place: `lights`, offsets in pixels from the middle, a new field of its picture's file, `EndingArtData`, empty in the endings' own; the golf course two far apart, -16 and 16; the marina five, evenly spaced, every 10 from -20 to 20; the coffee window three side by side, -4, 0, 4; the dog beach three far apart, -18, 0, 18), the mark with its words, the two that go out, the one light of a later raft; its lights in the night's `glints()`. The horizon's lights of before stand in the same free band.
- [ ] 2.2 The row (`crossing_hud.gd`): the dangers, then the cutter's last words for their 3 s (none after a chase), then the lights' lines; the one line of a later raft; the names from this peer's own profile. Two states more, `hint` and `short`, in the four `landfall_*.tres`.
- [ ] 2.3 Import, smoke and GUT pass.

## 3. Tests and documents

- [ ] 3.1 `test_tres_luces.gd`: the plan's times for the raft, the sail and the Stream, with and without the fisherman, on 2,000 plans: every beat but the reef where it is today, nothing in the ten seconds, the coast up at least 17 s before the reef; the false lights' seconds as before; for the seven gaps, a raft left alone passes the same five on each of the three lights; every deal of three hints in two rows of the row's own wrap, in both languages.
- [ ] 3.2 `test_tres_luces_solo.gd`, exactly 1 player, offline: each light by the paddle, letting go after three seconds; from the cutter's shadow, hands off, a paddle held since before, one second toward the middle, and the far light after the latest chase; a raft broken before the lights lands with the energy of a 150 s crossing, and one broken on the reef at the light it had taken; no overshoot at 160 s without a compass; a set sail; a known place by its name; the fisherman.
- [ ] 3.3 `test_tres_luces_net.gd`, a host and two clients: two against one, one each way on the line and in the cutter's shadow, a joiner and a rejoiner after the choice, a second raft caught in the middle of choosing, the same reef and the same place on all.
- [ ] 3.4 Captures looked at one by one: the coast by day, by night and in a norte, with every panel up, in large letters, on a phone, with four aboard.
- [ ] 3.5 The bot: `--light=ahead|left|right|random` (ahead by default). 60 careful runs and 60 of a veteran alone, and 20 with four, before and after, on the same numbers (a novice seldom gets this far): how many reach the end of the sweep, how many of those land, what is left of the raft. The line, written before measuring: of those who reach the end of the sweep, no more than 5 in 100 fewer land. If it does not hold, `lights_s` goes from 10 down to 7. The table goes in the pull request and to the Duet chat.
- [ ] 3.6 `docs/GAME_DESIGN.md` (the last crossing), `docs/ISLANDS.md` (the final approach), `docs/v2/new-content.md` (built), `tasks/tres-luces.md`.
- [ ] 3.7 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
