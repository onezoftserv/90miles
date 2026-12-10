# Proposal: radio-de-faena

## Why

Day and night sound the same at camp: the sea, and at night the crickets on top. The night is when the patrol listens and the players should be quiet, but nothing in the sound says so. The study's "Radio de faena" row ("day work has a radio; silence at night means be quiet") gives the day a sound of its own that the night takes away: a small, tinny radio that plays while people work at camp.

## What Changes

- **A work radio per peer.** `WorkRadio` (one per peer, under the HUD beside `RunSounds` and `DangerMusic`) plays the loop `radio_faena` while all of these hold on this peer:
  - it is dawn or day (never dusk, never night);
  - somebody's work landed a tick (the work tells of `work-wobble`) within 7 tiles of a camp thing (a fire, a bench, a build site, a raft) in the last 20 s;
  - the music's danger state is off (`DangerState`, read from this peer's `DangerMusic`) and its patrol layer is silent;
  - this peer's player is alive, on the island, and within 16 tiles of that camp thing (full within 4).
- **It goes when a threat engages.** The danger state turning on, or the patrol layer coming up, asks the loop down to 0; the loop's own fade (2.5 s) takes it out. It comes back when the calm does, if the work is still going.
- **An invented loop.** Two bars at 100 of our own bright figure in C (a broken C chord answered by a broken G7 on a thin square, a plucked bass, a stick), every voice squeezed into a small speaker's band and crushed to 6 bits, over a breath of static. Made by `tools/audio/sfx.py` from `tools/audio/sounds.json`. It quotes no song, names no station and has no voice.
- **Numbers are data**: `game/resources/work_radio_tuning.tres`. Listing the night phase there is refused by `problems()`.
- **Sound only.** It writes nothing to the run and no creature, soldier or boat hears it: the radio is a mood, not a noise source. "Be quiet at night" is said by its absence.

## Solo

One player's work is work: a solo player offline hears the radio from their own ticks (`test_work_radio.gd`, exactly 1 player). No rule needs a teammate. In co-op each peer decides for its own player: the one at camp hears the radio, the one fishing across the island does not.

## Calls made without the owner (review after playing)

1. **No radio item.** The radio is not a thing in the world: it plays wherever there is camp work. A found radio that turns it on and off (the brief's option) needs an item, an icon and a place to stand it; left for a later change.
2. **Dawn counts as day, dusk does not**: the radio going quiet at dusk is the warning that night is coming.
3. **The patrol layer silences it too**, not only the danger state: a boat on the horizon is when you want to hear the motor.
4. **No bolero guitar on the raft** (the study's second half): the crossing has its own sounds and its own change to come.
5. **It is not a noise the patrol hears.** A radio that gives the camp away would be a stealth rule, and a good one, but it changes the simulation.
