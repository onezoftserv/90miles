# Proposal: relleno-de-goma

## Why

An inner tube is the raft's flotation (2 to build it) and one fender (the defensas). A third tube has nothing to decide. The DST study's "Relleno de goma" row asks for a tire that goes on the raft or on the body; the owner's brief for this wave makes it a float, not armour: lashed to the raft it is integrity, slung on the body it keeps a swimmer alive. One tube, one use.

## What Changes

- **On the raft: the relleno de goma.** A new fitting, `raft_relleno.tres`: 1 inner tube and 1 rope at the raft, 12 s (a Mecánico in 6 s), +15 to the raft's maximum and to its integrity. It shows on the raft as a tube at the bow. It stacks with the defensas (the other use of a spare tube) and the tanque de flote.
- **On the body: the tube in hand.** An inner tube that is the item in the player's hand is worn, slung across the chest. A rider who falls in with it keeps it (the sea does not take it), pays half the energy to keep up with the raft, loses health half as fast with no energy left, and climbs back, or is pulled back, in half the hold (1.5 s alone, 1 s pulled). The price: the hand and the slot are the tube's, and the wearer swims at three quarters of their speed, on an island too.
- **One tube, one use.** A tube lashed to the raft is consumed; a tube on the body is not on the raft. A tube carried in the pack but not in hand does neither.
- The inner tube gets the description it never had, saying so.

## Solo

Both uses are one-player actions. The body use matters most solo: nobody is aboard to pull a lone swimmer, and the tube halves both the drain and the 3 s climb. Tests run with exactly 1 player, offline, plus one two-rider pull (`test_relleno_de_goma.gd`).

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Fitting | 1 inner tube + 1 rope, 12 s, +15 integrity | `recipes/raft_relleno.tres` |
| Swim speed worn | ×0.75 | `floats.tres` `swim_speed_factor` |
| Energy to keep up | ×0.5 | `sea_drain_factor` |
| Drowning with no energy | ×0.5 | `drown_factor` |
| Climb or pull hold | ×0.5 | `board_hold_factor` |

## Calls made without the owner

- "Worn" is "in hand": the game has no worn slots yet (`docs/REFERENCE_DST.md` rejects a hand slot and keeps one worn slot for later). In hand is deliberate, visible on the strip and costs the tool verb, with no new screen and no new item.
- It is a float, not the bite armour of the study's row: this wave's brief asked for the float.
- The life vest (`life_vest`, in the item list since content-batch-3, with no behaviour) is one more row of `floats.tres` when the owner wants it; not added here.
