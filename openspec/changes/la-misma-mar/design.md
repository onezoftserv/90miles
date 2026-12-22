# Design: la-misma-mar

## Decisions

**D1. A crossing is named, not counted.** Its dice are the hash of the run seed, the journey index of the island left, the route and how many times the run launched that route from that island before (`SeaDice.seed_for`). The number the session gives its crossings would not do: it starts again when a kept run goes on, and it counts what happened before, so one more try on island 2 would have changed every sea after it.

**D2. Another try is another sea.** A party the coast guard sends back launches again from the same place. With the try left out of the name they would sail the very sea they had just learnt by heart. With it in, they meet a new one, and it is the same new one for everybody who is sent back once.

**D3. Quitting at sea changes nothing.** A run is kept on the island, before the launch. Going on from there launches the same try, so it meets the same sea: there is nothing to win by closing the game when a squall shows. `RunRecord.launches` goes in the kept run (`RunSnapshot`), and the next crossing takes the number it would have had, which its lightning is dealt from.

**D4. One draw, then a purse for each part.** `CrossingPlan.roll` takes one number from the crossing's dice and gives the length, the squall, the sharks, the paced beats and what is added to them dice of their own from it (`SeaDice.part`). Before, they shared one line of dice: a squall already in the sky skipped a draw and changed the sharks and every rock behind it. In a shared seed two players with a different sky, or two parties of different size, now differ where they should and nowhere else.

**D5. The creatures aboard come from the same place.** The ones that ride along and the bird's choice of head were already dealt from the run seed, by the crossing's number. They now use the crossing's seed (`Crossing.sea_seed`, the host's), so a kept run meets them too.

**D6. The host deals.** A client reads no seed of a crossing; it gets the plan and the creatures as before. Nothing new is sent.

**D7. The plants look at this island.** `Matas.furnish` asks what lies on the ground so as not to grow over it. The last island's pick-ups are freed at the end of the frame, so they were still there to ask. It now skips what is on its way out.

**D8. The bot plays the game's seas.** The run bot used to put seeded dice of its own in the shell, which is why nobody saw that the game had none. It no longer touches them. `--sea=<n>` asks the shell for other seas on the same islands (`GameShell.another_sea`, 0 in the game), so a count can tell the islands' share of a result from the sea's.

**D9. Left for v2.** The daily's plan (`docs/v2/daily-seeds-challenges.md`) lists what else is loose: where the creatures of an island stand as the party lands, the snare's and the fish trap's catch, what a raw meal does to the stomach, a hidden animal's bite and a thief bird's grab. They hang on what a player does and when, so they are not a sea or an island to share, and each is small. The seed's version number goes there too.

## What shifts

Nothing in the odds. The crossing's number tables, chances and lengths are untouched, and 24,000 rafts' crossings (4,000 runs of six) rolled the old way and the new one agree to a few in a hundred on every kind of beat and every piece adrift (length 95.8 s and 95.8 s, sharks 0.75 a crossing and 0.75, squalls 0.23 and 0.23, coconuts 0.51 and 0.52).

What shifts is which sea a seed gets. The bot's old seas were its own and nobody could play them, so **a bot result for one seed from before this change cannot be set beside one from after it**. Measured on `27900ca3`, with this change and without it, in runs won:

| Bot | Runs | Before | After |
| --- | --- | --- | --- |
| Careful, alone, sees 11 tiles; seeds 1 to 20 | 20 | 14 | 16 |
| The same, seeds 1 to 40, four seas each | 160 | 84 | 99 |
| The same, seeds 41 to 80 | 40 | 25 | 23 |
| Careful, four players, seeds 1 to 20 | 20 | 8 | 7 |
| Novice, alone, everything carried over, seeds 1 to 20 | 20 | 1 | 0 |

The careful player alone won 109 of 200 before and 122 of 200 after (55 and 61%), which is what chance gives two such counts one time in five. Its runs last as long (42.5 and 42.8 minutes), mend as often (7.3 and 7.0) and are caught as often (one in ten). Of the 40 seeds with four seas each, 28 both landed and lost: the sea decides as much as the island does. Twenty seeds counted once are therefore no measure of a change of a few in a hundred; the same seeds with `--sea=1`, `2` and `3` as well give four times the runs on the same islands.

The same seed played twice now gives the same run to the second, 20 of 20, in the seas a player meets.

## What other games do

- **Shattered Pixel Dungeon** (`Dungeon.java`, `seedCurDepth` and `seedForDepth`; `Level.java`, `Random.pushGenerator`): each floor has a seed of its own, from the run's seed and the depth, and is built inside a generator pushed for it and popped after, so nothing done on one floor moves the next. Borrowed: a seed for each leg of the trip by where it is. Rejected: going through the run's dice until the right one comes up; a hash names the leg at once.
- **Brogue CE** (`RogueMain.c`, `initializeRogue` and `startLevel`, `levels[n].levelSeed`; the separate `RNG_COSMETIC` stream): every level's seed is dealt as the game starts, and what is only for show draws from another stream. Borrowed: streams that cannot disturb each other, here one for each part of a crossing. Rejected: replaying a whole game from its key presses, which needs every roll and every frame to be the same.
- **DCSS** (`random.h`, `rng::subgenerator`; the manual's "Seeded play"): the same seed gives the same dungeon while the version is the same, some places are left out by name, and seeded games are scored apart. Borrowed: saying plainly what a seed covers (D9). The scoring belongs to v2.
- **Don't Starve Together** (our note "Seeds" in `docs/REFERENCE_DST.md`; no wiki page describes one): the world comes from a number the player hardly sees and cannot easily use again. Rejected: a seed that cannot be shared is worth nothing to a friend or to a bug report.

## Solo

One player offline is their own host: the dice, the count and the kept run are all theirs, and nothing waits for a second player. Every test but the two on the names and the parts of a sea is played by one.
