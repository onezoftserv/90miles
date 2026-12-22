## Context

Read in the code at `5f42786b`, and the change to `_finish` tried on a scratch copy (alone, a Médico at Ánimo 80: caught on land and rammed at sea; `v2-specs/facts/d5-score-and-release.md`, Part 2).

- Three states of `beat_la_captura.tres` hold the effect `TRAVEL_NEXT_ISLAND`: the plea's outcome, Marisol's and Caridad's letter (`State_trato`). `CaptureScene.goes_on(outcome)` finds any of them.
- `CaptureScene.stays_for_want_of_an_island(outcome)` already turns a release into being set down here, when `has_next_island` says there is none. `_finish()` then marks the visit's acta, calls `release_here` and skips the travel.
- That works **on land only**. The Cuban cutter catches the party at sea, off the island it has left: the island is still loaded, with its players away (`left_island`) and its routes gone. Tried: setting the party down there with today's code leaves the player standing on a beach the game thinks is empty, with no way to launch again. The island has to be loaded anew.
- The lines take conditions (`FLAG_SET`), and run flags reach every peer.

## Goals / Non-Goals

**Goals:** no free miles in a daily, on land and at sea; lines that say what happens.

**Non-Goals:** the persuasion check itself, its Ánimo or who passes it; the American cutter, which never lets go; the final crossing, where the end is *Devuelto*; the challenge Operativo nacional, which will ask for the same rule and gets it by adding itself to `RunKind.carries_on`.

## Decisions

- **D1. All three outcomes, not only the plea.** The rule is about miles, and all three give the same ones. One question in code covers them, and a fourth that somebody writes next year.
- **D2. `RunKind.carries_on(session) -> bool`:** false for DAILY and REPEATED, true for the rest. A repeated daily is the same trip, so it has the same rules. `stays_for_want_of_an_island` becomes `stays(outcome)`: a release, and either no island ahead or a run that does not carry on.
- **D3. At sea the island is loaded again.** `CaptureScene` gets three callables from `IslandTravel.setup`, beside `has_next_island`: `carries_on()` (D2), `at_sea()` (somebody still alive in the party rode a crossing that has ended since this island loaded: a rider of one of `_results` whose body is not dead; `_results` alone would not do, because it keeps the crossing of a teammate who sailed on their own and drowned while the rest were caught ashore) and `put_back()` (`party_moving.emit(false)`, then `_relocate(history.current_id(), history.current_index())`). In `_finish`, a release that stays and is at sea runs its effects without the travel and then `put_back`, and does **not** call `release_here`. The index does not grow, so it does not bring back the dead, as a landing on a new island would (`ComeBack.bring`).
- **D4. What is found on going back.** The island is as its number lays it, with its loot on the ground again, as a return to the island before already does. What the run has claimed for good stays claimed (`RunRecord.claims`). The furthest mile stays: it was sailed.
- **D5. One flag for the words.** The host sets `suelta_aqui` before the lines of a state that lets go are picked and clears it when the scene ends. Five lines ask for it (the plea's two, the letter's two, Marisol's) and their five old ones ask for its absence. "Este cayo de aquí al lao" is true in the three places: caught on it, caught just off it, or on the last one.
- **D6. The pleas keep their words.** The Médico asks for the next cay and gets this one. That is a negotiation.
- **D7. Not a rule for every run.** It would take a good story from the normal game to mend the arithmetic of the daily.

## References

- **Shattered Pixel Dungeon** (`Dungeon.daily`; `ScrollOfTeleportation`, `Chasm.heroFall`): a daily has no rules of its own there; falling down a chasm saves a floor and costs health. Borrowed: a shortcut is fine when it costs.
- **DCSS** (`transporter`, `hatches`; `hiscores.cc`, `scorefile_entry::init`, which scores experience and runes and only writes the depth down): same. Rejected: leaving it to the player's conscience.
- **Brogue CE** (`Items.c`, `POTION_DESCENT`): same.
- **Don't Starve Together** (wiki "Florid Postern", "Touch Stone/DST"): being saved puts you where the saving thing stands, never further on. Borrowed: that.

## Risks / Trade-offs

- **A dealt Médico or Maestro is hard to catch for good:** passing the check every time, they lose nothing but the time of the scene. Everybody has the same oficio that day, so it is fair; whether it makes those days longer is asked of the bot when the oficios are measured (`el-oficio-que-te-toque`).
- **The free loot of an island loaded again.** It costs a raft and a day's work to be caught at sea. Noted, not mended.
- **A patrol in port** for 300 s after each scene, as today.
