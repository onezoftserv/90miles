# Proposal: golpe-de-mar

## Why

Every crossing beat so far is answered with the paddles (rocks, debris), a walk (leaks, flotsam, the fin) or the lashing a whole minute ahead (the squall). The study's row ("Golpe de mar": a warned swell to brace for) asks for a short, readable beat with its own verb: see it, stop what you are doing, hold on. It makes the deck's centre matter, gives the lookout something new to call, and throws careless riders into the water where lo-que-se-lleva-el-mar takes what they held.

## What Changes

- **A new beat kind in the plan.** `CrossingBeat.Kind.SWELL`, with the side it comes from (west or east). `CrossingPlan.roll` adds at most one a crossing to a vessel's plan (a 50 % chance, 10 points more per ramp stage), in the middle of a gap that leaves the pacing's minimum on both sides, never in the calm start, a squall's blow or after the reef line. Swimmers' routes roll none. The roll uses a generator of its own, so every existing plan keeps its beats.
- **A readable warning.** 6 s before it lands (a lookout adds the vigía's lead) the HUD calls it with its side ("¡Golpe de mar! Izquierda. ¡Agárrate!") and a long foam crest is drawn moving in from that side until it reaches the deck.
- **Brace is a hold.** While a swell is coming, the lashings at the deck's centre (a board's own middle) offer "[E] Agarrarse a las amarras", above every other job in reach. The rider holds on for as long as the button is held and must still be holding when it lands.
- **Or lose footing or integrity.** When it lands the vessel is shoved 2.5 tiles off its line, away from the swell (within the paddling limit). Every rider aboard who is neither holding on nor tied down goes into the water (the usual 10 energy). A shared vessel loses 12 integrity only if nobody aboard held on or was tied; on boards, each board whose rider did not hold on loses 8.
- **Lines after.** "Aguantaste el golpe." or "¡Te barrió el golpe de mar!".

## Solo and party

- **Solo:** one hold saves both the rider and the raft; not holding costs the fall and 12 integrity. A rider already tied down is safe and so is the raft.
- **Party:** each rider saves themselves by holding on; one hand at the lashings (or one tied rider) is enough to save the raft. Nobody needs a teammate.

Tests run with exactly 1 player offline (`test_golpe_de_mar.gd`), with two riders, on boards, and host and client (`test_crossing_sea_changes_net.gd`). The run bot holds on (2026-12-10).

## Numbers (provisional, all data: `game/resources/swell_tuning.tres`)

| What | Value |
| --- | --- |
| Chance a crossing / per stage / most | 0.5 / +0.1 / 1 |
| Warning | 6 s |
| Must have held for | 0.3 s when it lands |
| Shove | 2.5 tiles |
| Raft hit when nobody held | 12 |
| Board hit under an unbraced rider | 8 |
| Hold-on priority | 4 |

## Calls made without the owner (review after playing)

1. Losing footing is falling in, not a stun on the deck.
2. The shove happens whether or not anyone held on; it can put the raft in a rock's lane.
3. Holding on is at one fixed place, so it competes with the paddle: brace or steer.
4. A tied rider counts as braced, which makes staying tied a real (slow) option.
5. No sound; the crest is drawn shapes.
