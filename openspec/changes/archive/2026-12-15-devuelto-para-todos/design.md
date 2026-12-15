# Design: devuelto-para-todos

## Context

On the final crossing the cutter's ram calls `Crossing.catch_all()` on the host: every living rider becomes a captive aboard the cutter and the crossing ends caught (`CrossingResult.caught`, sent with the crossing's end). Each peer's shell hands the result to `IslandTravel.crossing_ended`, which holds the riders and asks `check()`. On the host, `check()` first asks the capture keeper (`CaptureScene.holds_travel`), which sees the whole party caught, holds the travel and routes it (`CaptureOutcome.resolve(final)` → `run_devuelto` → `end_devuelto` to every peer → `IslandTravel.end_devuelto` → off the chain, OVER, no landing). On a client `holds_travel` is false by design (the host decides captures), and the captive flags arrive through `PlayerNet`'s state after the crossing's end. So the client's `check()` found everyone waiting on the last island and called `_mark_landed()`.

Evidence (job 150780179031): host profile `{runs 1, landings 0, level 3, keepsakes [..., pluma_galleguito]}`; clients `{landings 1, level 0, keepsakes [..., llave_almendron]}`; the Pluma's unlock is "Que te agarre el guardacostas" (count 1), which only the capture scene or `devuelto_reached` counts. The crossing's sea is rolled from an unseeded generator, so the same seed's final crossing differs between runs (20 beats in CI, 23 locally); the local replay was not rammed and passed.

## Decisions

- **Read the ram from the result, not the flags.** The result is part of the crossing's end on every peer; the capture flags are synced state that can trail it. Every living rider of a rammed crossing is a captive by `catch_all`'s rule, so the result says it exactly.
- **Ask the host's own rule.** `caught_whole_party()` builds `CaptureRules.Member`s from the session with the rammed riders marked captive and asks `CaptureRules.is_whole_party`, the rule the host's keeper routes by, so host and client agree on the same facts. A teammate free elsewhere makes it false on both, and both land.
- **Wait, never decide.** A client only keeps the run open (`Outcome.PLAYING`); the host's `end_devuelto`, already an RPC to every peer, ends it. Once the run is off the chain the guard no longer applies, so `check()` answers OVER with no landing.
- **Only when a capture keeper exists.** Without one nothing would answer, so the old landing stands (no session lacks one today).
- **Rejected: a host "landed" message for every landing.** Every other landing already agrees on every peer, because each computes it from the same results and held riders; only the capture is host-only.
- **Rejected: clients reading the capture flags.** They trail the crossing's end, which is the bug.

## Reference games

No game mechanic changes: el-estrecho's rule stands, and this makes every peer follow it. Nothing is borrowed or rejected from Shattered Pixel Dungeon, Brogue CE, DCSS or Don't Starve Together.

## Risks

- A client that sees another member's state differently at that moment (a downed flag in flight) could wait where the host lands. That member would be on the island, which keeps the run open on both peers anyway until they leave; a member already waiting on the far shore has had its flags synced long before.
