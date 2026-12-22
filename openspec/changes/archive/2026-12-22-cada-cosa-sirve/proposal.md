# Every item earns its place (`cada-cosa-sirve`)

## Why

38 whole runs were played by the run bot (careful alone and in pairs, rusher, novice) with every item counted: laid, taken, used up, left lying. Read beside every script and table that names an item, they show what earns no place. This change deals with everything but the mirror and the conch horn, which are `que-te-vean`:

- **The expired pills** did nothing unless Doctor Alfredo was in the party, though two traders sell them.
- **The bicycle tubes** lay on most islands (25 of 37 runs) and needed resin at a bench. Resin comes with a boat to repair, on later islands; the benches are on the first ones.
- **The tire** is sold by Ramón where there is no bench, and its text promised a raft fender that was never built.
- **The conch** left a horn per conch: a bag of horns.
- **The sleepy bait** had two ways to be made from the same two things.
- **The ration book** was only worth a few points to a trader.
- **Driftwood, dry grass, rope, tarp, knife** and the keepsakes said nothing on their card; hardwood and nails said something wrong.

## What changes

- One expired pill can be swallowed: half the time it heals, one time in ten it poisons (the odds `docs/ITEMS.md` always gave); a Médico never takes a bad one.
- Two bicycle tubes and a **cloth** make an inner tube at the bench.
- A blade and a rope cut a tire into sandals anywhere.
- An eater who already carries a horn leaves the next shell behind.
- The bait's bench recipe goes; the mushroom's own use stays.
- The ration book is tinder.
- Every item says what it is for on its card, and a test reads the whole catalog so the next one must too.

## Impact

- Specs: crafting-inventory, inventory-hud.
- Code: a use verb (`SWALLOW`), `ItemData.remainder_once`, the item card's fallback; the rest is data.
- No difficulty number changes: no meter, drain, creature or spawn count is touched.
- The run bot prints a `RUNBOT items` line a run.
