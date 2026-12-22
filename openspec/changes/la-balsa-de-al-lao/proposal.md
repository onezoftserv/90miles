## Why

`los-otros-balseros` put other rafters ashore. On the water the party is still the only raft on the Strait, and nothing done to those people on a cay is ever felt again until the credits.

## What Changes

- On a raft crossing left from island 2 or later, one time in seven, another raft rows by with the run's own balseros aboard.
- A rider hails them from the rail (*Saludar a los otros balseros*): Ánimo for everybody aboard.
- What the party did ashore changes it: the ones it helped throw something over; the ones it robbed see the raft and row the other way, and nobody can hail them.
- `EncounterTuning` learns moods (by run flag), a sighting line, being hailed instead of fished out, lanes of its own and dice of its own.

## Capabilities

### New Capabilities

### Modified Capabilities

- `crossing`: the other balseros' raft.
- `art-pass`: how it is drawn.

## Impact

- Code: `scripts/crossing/encounter_mood.gd`, `other_raft_art.gd` (new); `encounter_tuning.gd`, `crossing_encounter.gd`, `crossing_plan.gd`, `rescue_point.gd`, `crossing.gd`, `crossing_hazards.gd`.
- Data: `encounter_otra_balsa.tres`, a weight-0 row in the flotsam table, two HUD words.
- Every other beat of every plan is unchanged.
