# Proposal: desbaratar

## Why

A rain catcher costs the run's tarp and stays behind when the party launches. Since the journey became a chain of islands (`la-travesia`), that is a real choice with no way to make it: leave the catcher up for tonight's squall, or have the tarp tomorrow for a toldo or a sail (`vela-de-lona`). The reefs make it sharper: they have no workbench, and the catcher is a bench build, so today no reef can ever have one. The study's rows "Desbaratar" and "Kit desarmado" ask for both halves: take it down, and carry it as a kit that goes up in a second.

## What Changes

- **Taking a structure down.** A recipe may say how its finished structure comes down: `dismantle_s` (the hold) and `dismantle_returns` (what the player gets). The rain catcher is the first: hold interact on an empty catcher for 3 s ("[E] Desarmar Recogedor de lluvia") and it becomes a carried kit, the *Recogedor desarmado*. A catcher holding water gives the water first. What does not fit the player's hands lies on the catcher's cell. The host does it; a client only sees the catcher go.
- **The kit.** One item (weight 4, the tarp's 2 and two sticks). On open ground with nothing built within 1.5 tiles, holding interact for 1 s sets the catcher up again ("[E] Armar Recogedor de lluvia"), with no workbench: so a reef can have one. Or it is taken apart from the inventory ("Desarmar", 2 s): the tarp and two of the four sticks come back, the kit is gone.
- **The toldo is not a structure.** It is a raft fitting and rides with the raft; this change does not take fittings off.

So the three options are: leave it up (water tonight), carry the kit (water on the next island, where the bench could not give it), or take the kit apart (a tarp for the sail or the toldo).

## Solo

Every step is a one-player hold. One offline player takes the catcher down, carries the kit, sets it up and takes it apart alone (`test_desbaratar_solo.gd`, exactly 1 player, offline).

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Take-down hold | 3 s | `recipes/rain_catcher.tres`, `recipes/rain_catcher_kit.tres` `dismantle_s` |
| What comes back | 1 kit | `dismantle_returns` |
| Kit set-up | 1 s, on beach, dune, rock, scrub or shingle | `recipes/rain_catcher_kit.tres` |
| Kit taken apart | 2 s; 1 tarp, 2 driftwood | `items/rain_catcher_kit.tres` |
| Kit weight | 4 | the same file |

## Calls made without the owner (review after playing)

1. Taking down always gives the kit, and the kit is what is taken apart for the tarp: one button on the structure, and the choice is made later, with the kit in hand.
2. Two of the four sticks are lost when the kit is taken apart, so building, packing and unpacking is never free.
3. Only the rain catcher has a rule. A fire has none (it burns down), and the raft's fittings are not structures.
4. A new use action, "Desarmar" / "Take apart", because none of the thirteen fitted.
