# Proposal: a-flote

## Why

The harsh review of 2026-12-12 (main 8edb713, Broken 12; reef-and-finale F10) found that a raft that breaks at sea ends the run. After a break nobody can climb back and `VesselIntegrity.repair` does "nothing for a broken vessel". Swimming costs 3 energy a second and drowning 10 health a second, halved on the wreck's tubes. So a break before about the last 60-85 s of the 150 s Strait is a death with nothing to do but watch the energy bar: careful solo seed 2 broke at 66 s and drowned at 119 s. The Strait is the game's finale, and its worst moment offers no decision. In Don't Starve Together a boat dies by attrition you can fight (leaks you patch under pressure); here the last hit is the end.

## What Changes

- **A broken raft floats once more.** While a raft's shared deck lies broken, a rider in the water who carries 2 driftwood can hold interact for 4 s at the sunk deck ("Reflotar la balsa"). The host takes the 2 pieces, the raft floats again at integrity 20 (never above its maximum), its deck comes back under the riders with its toldo's shade and no leaks, nobody clings to a tube any more, and everyone climbs aboard the usual way. Data in `crossing_tuning.tres`: `refloat_item` driftwood, `refloat_count` 2, `refloat_hold_s` 4, `refloat_integrity` 20.
- **Once a crossing.** A raft floated again that breaks a second time stays broken.
- **The wood can come from the sea.** Driftwood drifting by is taken by a swimmer who touches it, as today, and counts.
- **Said where it matters.** When the raft breaks and can float again, the crossing's line says "¡Se desbarató la balsa! Con 2 maderas se reflota, una vez na' más." for 6 s; when it floats, "¡Flota otra vez! Súbanse, que no aguanta mucho." The re-float prompt is offered only to a swimmer who carries the wood.
- **Only a raft.** Boats, boards and swimmers' routes have no re-float: a boat is no raft to lash together, and a broken board stays sunk.

## Solo

Works with exactly 1 player, offline: the lone rider in the water floats the raft with their own wood and climbs back aboard alone. 1-player tests in `test_a_flote.gd`; host and client in `test_a_flote_net.gd`.

## Capabilities

- Modified: `crossing` ("Vessel integrity").
- Added: `crossing` ("A broken raft floats once more").

## Impact

- Data: `crossing_tuning.tres` (`refloat_*`), `crossing_text.tres` (`broke_refloat`, `refloated`), `hud_text.tres` (prompt `refloat`).
- Code: `VesselIntegrity.refloat` and `refloated`; `RescuePoint.Kind.REFLOAT`; `Crossing.can_refloat`, `can_refloat_by`, `refloat_by`, `_raise_deck`, `_show_refloated`, the client's state read; `CrossingSnapshot.refloated`; `CrossingHud` lines.
- Balance: a mid-crossing break is no longer certain death for a party that kept 2 driftwood; the run bot never uses it, so its numbers do not move.
