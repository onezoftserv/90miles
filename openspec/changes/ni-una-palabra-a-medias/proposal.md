## Why

Readers of `la-cuenta-da` found five places where the game still said something else than what it promises:

- Whoever lay down on the dry rock of a cave's low-tide chamber read "(Energía +100)" and was woken after seventy seconds by the tide, 37 to the good: 49 slept, less the 12 that the flood takes from whoever it catches there.
- A Fogata goes on being built beside whoever lies down, and working makes one hungrier: the offer did not count it.
- One stick put in a Fogata, and the rest still to be found: the hands stayed "at work" on it for as long as its builder stood or slept beside it, and hunger went twice as fast all that while.
- Two glasses of sea water and then work on the raft: Sed falls 0.87 a second, 0.5 of it from the salt and 0.25 from the job, and the word beside it was "obra". Whoever puts the tools down goes on drying.
- A word that a note would cut is not drawn meanwhile (`como-lo-traes`). It asked that of the word's plate and not of its letters, so nearly every note took Energía's word away without touching it; and while a word waited its seconds ran, so the "+49" of whoever had just got up could be over before anybody read it.

## What Changes

- The offer to lie down counts the chamber's tide as it does the beach's, with what that flood takes, and a build that goes on by itself as it does a job at the bench.
- A build that lacks what it is made of is nobody's work until it is in.
- "sal" and "tóxico" are said beside the raft's work too, when Sed falls clearly faster than the place and the job explain, and about as much by them as by the job, or more.
- A word that the note at the top only comes near stays, and one that waits under it is as fresh when it comes back. The seconds of what a rest did wait with it.

No balance number changes. Hunger is no longer doubled beside a build that nobody can work on.

## Capabilities

### New Capabilities

### Modified Capabilities
- `survival-meters`: a new requirement beside "What a night's sleep pays is said".
- `crafting-inventory`: a new requirement beside the build sites'.
- `ui-shell`: two new requirements, beside "Why a meter moves" and "A window at the top never cuts the word beside a bar".

## Impact

- `tide_keeper.gd` (`dry_left_s`, `catch_takes`), `rest_keeper.gd`, `rest_forecast.gd`, `crafter.gd` (`is_crafting`), `work_shown.gd`, `build_site.gd` (`standing_at`), `meter_why.gd`, `waking_bill.gd`, `why_tags.gd`, `meters_hud.gd`.
- Nothing new is sent between peers.
