## Why

The owner asked for a full pass over the art, "looking at each thing by itself, ... even the pixel art decisions and sizes". Beside a person of 16×28 px most animals were drawn for a 16 px tile: a shark was a fin on a blob no longer than a crab, the bull shark and the tiger were the same drawing made bigger, the sperm whale a grey loaf, a dog came to a person's ankle, and the birds were three lines. Several were pictures from packs with four near-equal frames, so they slid rather than moved.

## What Changes

- **28 animals drawn new**, each by itself, at the size it has beside a person: reef shark, bull shark, tiger shark, hammerhead, dolphins, sperm whale, crocodile, el Viejo, ray, moray, sea snake, boa, barracudas, remora, needlefish, rat, hutía, song bird, frigatebird, pelican, booby, stray dog, feral dog, tied dog, iguana, scorpion, ants and sea urchins.
- **They move**: tails sweep, wings beat with the body rising, dogs trot on four legs, the whale rolls under with its flukes last. Poses that were missing are drawn: the feral dog eats, lies calm and slinks; the tiger and the sharks have their own heads-on views.
- **A body shows through the water.** A swimmer's body was cut off at the water line. Now the part of a shark, a ray or a whale under the line shows, dark and tinted by the sea, and on a crossing it passes under the raft.
- **Foam has no black outline**, and the foam on a shark's line drifts along it.
- **One painter**, `tools/art/beasts.py`, draws all of them from code in the master palette, so no pack is needed for them.
- The sperm whale keeps two tiles farther off the raft, because it is longer now.

## Capabilities

### Modified Capabilities

- `art-pass`: the sizes, frames and water line of the animals.

## Impact

- Code: `creature_look.gd`, `creature_art_entry.gd`, `waterline.gdshader`; `cachalote.tres` (its place beside the raft).
- Art: `game/assets/art/creatures/`, `creature_art.tres`; tools `beasts.py`, `creatures.py`, `rim.py`, `check.py`, `palette.py`.
- Looks only, on every peer the same: no creature's speed, reach, sight, bite or footprint changes.
