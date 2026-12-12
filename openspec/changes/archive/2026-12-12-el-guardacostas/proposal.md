# Proposal: el-guardacostas

## Why

The adversarial review (2026-12-10) found no act-closing set pieces: the journey has three acts (`journey.tres`: "La costa", "El arrecife", "La corriente") and nothing marks the end of one. `docs/GAME_DESIGN.md` names a boss for each chain: the guardacostas cutter for the coast, the tiger shark for the reef (built: `el-tigre`), and the Florida Straits for the final crossing. The crossing has had the pieces of a cutter for a while (the island searchlight, la_captura, `ChainData.CrossingEvent.CUTTER_CHASE`, and `CaptureOutcome`'s note that "the cutter on the first crossing will call the same router"), but no crossing ever met one. This change builds the cutter. It closes act 1: the crossing that leaves the coast for the reef.

## What Changes

- **A cutter beat** (`CrossingBeat.Kind.CUTTER`, appended): the host adds one to the plan of the crossing that closes an act listed in `cutter_tuning.tres` (`acts = [0]`: the crossing out of the coast), after the tow and the bottle. It takes a window in the middle of the crossing that no other beat shares, clear of a squall's blow. If a squall's blow fills every possible window, the cutter stays in port and the riders are told so.
- **The pass** (`CrossingCutter`, host-owned, sent in the play state as `"cutter"`):
  1. **Warned.** The riders are told when the crossing starts ("Ojo: saliendo de la costa patrulla el guardacostas"). Then, 8 s before the sweep, the cutter shows on one side of the sea and the loudhailer speaks, in formal Spanish.
  2. **The sweep** (10 s). A beam 3 tiles wide sweeps back and forth from the cutter's side to just past the vessel's line. The vessel is spotted after 0.6 s in the beam, but only while someone aboard is on their feet: a rider who is tied down lies flat, and a swimmer is only a head in the dark water.
  3. **The chase** (5 s), once spotted. The beam locks on and the cutter comes in to ram. If the vessel is on the dark side, past the beam's reach, when the ram comes, the cutter loses it.
  4. **The ram.** Otherwise every living rider is captured and the crossing ends. The existing capture rules decide what happens next: La captura plays, and the party is released at the next island (a standing Maestro or Médico at morale 60) or restarts the previous island with no raft.
- **Three answers, each one rider's job:** tie down before the beam comes, paddle to the dark side and stay there, or, once spotted, paddle to the dark side before the ram.
- **What it looks like** (`CrossingCutterLook`, drawing only): the cutter's hull and its light at the sea's edge, the beam as a pale band down the sea, and the hull closing in during the chase. The HUD shows the warnings, the loudhailer lines and the outcome.
- **The run bot** answers it as a careful player would: it ties down for the sweep, and once spotted it paddles to the dark side.

## Solo

All three answers belong to one rider, so a lone balsero can always slip the cutter. They can tie down (a 1 s hold), paddle out of the beam's reach (the dark side starts 4 tiles from the line, and the paddle reaches 6), or, once spotted, paddle to the dark side within the 5 s chase. A lone rider who is caught goes through La captura as on an island. `test_el_guardacostas_solo.gd` meets the cutter with exactly one offline player: tying down slips it, paddling away slips it, and ignoring it gets them caught and sent back.

## Out of scope

- A cutter on the final crossing. That is `el-estrecho`'s, which reuses this pass for "the cutter's last pass".
- Dropping flotsam as a decoy, an engine sound, and the cutter's own pixel art (design.md D9).
