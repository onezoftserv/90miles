# Proposal: vela-de-lona

## Why

The crossing ramps up with the journey (`la-travesia`: longer, more rocks, more sharks), and the raft's fittings only answer damage (clavazón, defensas) or the sun (toldo). Nothing lets a crew buy a shorter crossing, and nothing asks them to do a job in the minute between a squall's warning and its blow (`squall-pressure`) except tie down. The run also has one tarp that the rain catcher or the toldo takes. A sail makes that tarp a three-way decision and gives the warning a job.

## What Changes

- **A new raft fitting, the *Vela de lona*.** 1 tarp, 2 driftwood, 1 rope, 20 s at the raft's work point like any fitting. The tarp is spent: the same tarp cannot be the rain catcher (or its kit, `desbaratar`), the toldo and the sail.
- **Faster.** A raft with the sail leaves with it set, and the crossing's clock runs 1.25 times as fast: 60 s of sea in 48. Everything in the plan comes that much sooner, hazards too.
- **The squall takes the wind.** From a squall's warning (or from the start, when the squall came with the party) to the end of its blow, a set sail gives nothing.
- **Furl it or lose it.** A sail still set when the blow lands rips: it is gone for good, the fitting leaves the raft (so the next island's raft has none and the tarp is lost), and the raft takes 10 more than the squall's 30. A furled sail rides the blow out and is set again afterwards.
- **The mast.** A point on the deck, a little astern of the lashing: any rider aboard (tied down or not) holds it 2 s to furl ("[E] Recoger la vela") or to set ("[E] Soltar la vela"). It draws the mast with the sail set, furled or torn.
- **Solo.** A crossing's only rider is also offered the furl where they stand, above every other job, while the sail must come down and the mast is out of reach: a 4 s hold from the paddle instead of 2 s at the mast.

## Solo

One offline player fits the sail alone (a raft job like the toldo), and at sea furls it from the seat with the longer hold or walks to the mast. `test_vela_de_lona.gd` runs with exactly 1 player, offline; one of its tests adds a second rider to show the seat is theirs only when alone.

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Inputs, time | 1 tarp, 2 driftwood, 1 rope; 20 s | `recipes/raft_vela.tres` |
| Pace | ×1.25 | the recipe's `VESSEL_CROSSING_PACE` modifier |
| Furl or set at the mast | 2 s | `sail_tuning.tres` `furl_hold_s` |
| Solo from the seat | ×2 (4 s), priority 5 | `solo_hold_factor`, `solo_priority` |
| A rip | 10 integrity | `rip_hit` |
| Mast | 0.75 tiles astern of the deck's centre | `mast_offset_tiles` |

## Calls made without the owner (review after playing)

1. Speed is the clock's pace, not a shorter plan: furling and ripping then cost time by themselves, with no plan sent twice.
2. The sail gives nothing during the squall's window, so the sky's 60 s warning and the plan's blow stay in step and furling early costs nothing extra.
3. A ripped sail also costs the raft 10: losing the tarp alone is no cost on the last crossing.
4. The beached raft does not draw the sail (the chip's pip and the fittings line name it); at sea the mast does.
