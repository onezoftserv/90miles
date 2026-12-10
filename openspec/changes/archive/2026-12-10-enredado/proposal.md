# Proposal: enredado

## Why

The cast net is in the item list with "3 fish per cast, also traps crabs" and does nothing; no island has fish at all, and against the night raid a player can only stand in the water or light a fire. The study's "Enredado" (engagement review) gives the net both jobs: fish from the shallows by a timed hold, or 8 seconds bought against a pack, after which it is a knot to undo.

## What Changes

- **The net in hand decides what interact does where you stand** (`HandWork`, beside the ground craft point; the hand is the selected slot, `tool-verbs`):
  - **Cast** ("Tirar la atarraya"): standing in shallows, brackish water or on a reef flat, a 5 s hold. It costs 4 energy and one use of the net and brings up 0 to 3 raw fish by weights 2:3:2:1 (about 1.25 a cast); what does not fit is lost.
  - **Throw** ("Tirarles la atarraya"): with a raid crab or a night thief within 4 tiles, a 0.4 s hold, pressed before anything else in reach. The net lands on the nearest and tangles every one within 2.5 tiles of it for 8 s: a tangled creature does not move, wind up, bite or steal. The throw tears 3 uses off the net and leaves it a *tangled net*; a net with 3 uses or fewer is gone.
  - **Untangle** ("Desenredar la atarraya"): with the tangled net in hand, an 8 s hold anywhere makes it a net again with the uses it had. It mends nothing.
- **A source.** About 1 island in 3 has an old net washed up on the tide line (`FoodSpots`, with `salpreso`'s salt).
- **Every peer sees it.** `Creature.tangled` is synced and a net is drawn over the creature.
- With `salpreso`, a net is a glut that rots: the fish is worth what you can salt or dry.

## Solo

Every verb is a one-player action, and it works on a reef: no bench, no teammate. Solo, the 8 s is time to reach the water or light a fogatica; in co-op one throws and the others carry the food off. Tests with exactly 1 player, offline: `test_enredado.gd`; host and client: `test_food_net.gd`.

## Numbers (provisional, all data: `food_tuning.tres`)

| What | Value |
| --- | --- |
| Cast | 5 s, 4 energy, 1 use, 0–3 fish (weights 2:3:2:1) |
| Throw | range 4 tiles, radius 2.5 tiles, 8 s, 3 uses |
| Untangle | 8 s |
| Net washed up | 0.35 of islands |

## Calls made without the owner (review after playing)

1. "Hitting them tears it" is not built (players have no attack yet); the throw itself tears 3 uses.
2. The throw has no aim: it lands on the nearest thief. An aimed throw waits for a throw action.
3. The net "also traps crabs overnight" (ITEMS.md) is left to `la-nasa`'s trap.
4. Fish come from any shallows without limit but the net's 15 uses; no cell is fished out.
5. The run bot never picks the net up, so its runs do not change.
6. The cast's dice are the host's `randf` (replaceable in tests), not the run seed.
