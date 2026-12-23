## Why

An animal's bite was its warning held a moment longer, and its death was its last picture turned upside down. The motion was right (`los-bichos-vivos`), but a rat bit with its mouth shut, a dog that sprang kept trotting in the air, and a dead crocodile floated on its feet.

## What Changes

- **Sixteen animals have their own pictures for what matters most**, drawn by the animals' painter:
  - the warning: the rat's back goes up, the iguana cocks its tail over it, the feral dog crouches;
  - the bite: the feral dog springs with its jaws open and lands with them shut; the rat and the iguana stretch out onto what they bite; the moray, the sea snake and the boa throw their necks out;
  - the death: thrown by the blow with the eyes crossed, then on its side, on its back or belly up (both dogs, rat, hutía, iguana, moray, snakes, the four sharks, both crocodiles, pelican, frigatebird);
  - the dive: the pelican and the frigatebird fold, plunge, take the thing and come up. The pelican's head goes under only in water; ashore it touches down and is up again.
- **The crocodiles blink**: now and then the two eyes on the water shut. Whoever sees it knows it is no log.
- **A bite ends where the jaws are**: how far each of the five that stretch reaches is measured again on the new pictures.

## Capabilities

### Modified Capabilities

- `art-pass`: the pictures of a warning, a bite, a death and a dive.

## Impact

- Art: 16 sheets and their frames in `game/assets/art/creatures/`, `creature_art.tres` (five mouths); `tools/art/beast_moments.py`, `beasts.py`, `creature_sheets.json`.
- Code: `creature_motion.gd` (a dive ashore).
- Looks only, on every peer the same: no creature's speed, reach, damage or time changes.
