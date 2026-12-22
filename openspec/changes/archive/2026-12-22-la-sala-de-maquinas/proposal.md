# Proposal

## Why

The freighter's stern is open water with nothing in it. ISLANDS §8 promises the reason to go there ("Engine room (flooded): the outboard, 3 dives; tiger shark hunts here") and BESTIARY names it as the way to beat El Tigre: "you do not kill it; you get the boat's engine out of the wreck in three dives while it circles, and leave."

## What Changes

- **The drowned engine.** In the flooded engine room the ship's diesel shows through the water with an outboard chained on it. Three dives of 3 s over it raise the outboard onto the catwalk.
- **Every pull is heard.** Each dive that counts calls the reef's tiger shark: from then on the engine room is what she prowls round. She keeps two tiles off any wall, so under the bulkheads and on the catwalk nobody is touched, and out over the engine everybody is.
- **A second painted warning** by the catwalk says both things: what is down there, and to hug the wall.
- **Taking it home** is the freighter's own problem: the outboard is a heavy find, and it goes out over the rotten passage, on all fours.
- **Solo:** one player makes the three dives and drags it out alone; the route by raft never needs it.

## Capabilities

### Modified Capabilities

- `island-generation`: the flooded engine room.
- `creatures-ai`: a call to the engine room.
- `art-pass`: the drowned engine.

## Impact

Changed: `HoleDive` (its middle may be a ship's spot; it calls a hunter), `PatrolCircleStrike.call_to`, `PoiData` (`dive_spot`, `dive_calls_id`, `dive_calls_range_tiles`, `dive_sound`), `PoiFittings`, `HullLook`, `WorldSounds`, the content check, `casco_carguero.tres`, `hull_carguero.tres`, `hud_text.tres`. New: the sheet `casco_motor.png`, `test_la_sala_de_maquinas*.gd`.

**Seeds.** No island's generation changes: the sign hangs on a wall and the dives are over water.
