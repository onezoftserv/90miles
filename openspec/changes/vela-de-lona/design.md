# Design: vela-de-lona

## Shape

- `ModifierData.Stat.VESSEL_CROSSING_PACE` (appended). `recipes/raft_vela.tres` is a VESSEL_UPGRADE with that modifier (MULTIPLY 1.25, scope VESSEL), so the raft's job list, its chip's pip, the fittings line, the crossing's fittings and "fittings ride with the raft" all take it with no script change. `VesselFittings.with_stat` names the fittings that carry a stat.
- `CrossingSail` (`game/scripts/crossing/crossing_sail.gd`, a RefCounted the crossing owns as `sail`) holds the state (NONE, SET, FURLED, RIPPED) and every rule: `refit` (a fitted raft leaves with it set and gets its points), `pace`, `in_squall_window`, `must_furl`, `toggle`, `on_squall`, and the wire (`code`, `read`).
- `Crossing` changes in seven small places: the field, `sail.refit(self)` in `setup` and when a client hears the fittings with the plan, `elapsed_s += delta * sail.pace(self)` on the host and in the client's run-forward, `sail.on_squall(self)` at the squall's hit, `"sail"` in the play state and its read, and `touch()` so the sail can ask for a state send. The play state rides every state message (on change and each second), so a joiner has the sail within a second of its snapshot.
- `SailPoint` (`sail_point.gd`) is an `Interactable`: the mast point (fixed on the deck, priority 0, draws the mast) and the seat point (follows a crossing's only rider while interact is up, priority 5, offered only while `must_furl` and the mast is beyond reach). Both only report the hold; `CrossingSail.toggle` runs on the host.
- `SailTuning` (`sail_tuning.gd`, `resources/sail_tuning.tres`) holds the holds, the priorities, the mast's place and the rip's hit, loaded lazily.

## Decisions

1. **Pace, not length.** The plan is rolled once and sent once. Scaling the clock keeps that: a furled or torn sail simply stops shortening what is left. The beats' positions are functions of the clock, so they slide faster under sail on every peer with nothing new sent but the state.
2. **Nothing during the squall's window.** The sky's warning counts real seconds and the plan's hit is in crossing time. With the pace at 1 from the warning on, the two stay in step, and the rule reads simply: warned, the sail is only a risk.
3. **Rip removes the fitting.** `crossing.fittings` loses the sail's id on the host and on each client that reads RIPPED, so the result, the snapshot and the next island's raft have no sail, by the existing paths.
4. **The seat is an emergency, not a station.** Offered only while the sail must come down, so it never steals the paddle's press in ordinary sailing; setting the sail again is done at the mast.
5. **Tied riders work the sail.** Tying down is how a crew rides the blow; a tied rider at the mast can still furl.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from `docs/REFERENCE_DST.md` and the study's row. No code, data table, number or text is copied from any game.

- **Don't Starve Together** (wiki pages as the notes name them, in our own words):
  - *Mast*: a sail is a part added to a boat that is raised and lowered by hand and makes the boat faster while it is up. Borrowed: a fitting worked by a held action that trades attention for speed. Rejected: steering by the sail and several masts stacking; our raft has one sail and its paddles.
  - *Boat* (parts on the deck), *Leak*: jobs aboard compete for the same few hands. Borrowed: the mast as one more station beside the paddles, the lashing and the leaks.
  - The rip is ours: it comes from `squall-pressure`'s forecast, which gives the crew a minute to act.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: none has vessels or weather to prepare for; nothing borrowed or rejected.

## Risks

- A raft with four or five fittings overflows the prompt's 30-glyph fittings line (three names fitted exactly). This change and others each add a fitting; the line needs a rule (short names or a count).
- 1.25 shortens every meter drain at sea by a fifth and brings hazards a quarter faster; if the sail turns out to be always right, raise the rip's cost or lower the pace in data.
- A squall already running at launch leaves 10 s to furl (4 s solo). The launch warning does not mention the sail.
- The furled sail has no sound, and the warning has no sail-specific line: the prompt and the mast's drawing are the only cues.
