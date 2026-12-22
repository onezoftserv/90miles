## Context

Read in the code and run on a copy of `la-misma-mar`; the table of every roll, with file and line, is in the project files (`v2-specs/facts/d1-loose-dice.md`).

- Six files call the global `randf()` for something that changes the game: `hand_work` (net, spear, line), `effect_applier` (sickness, and which of several outcomes a thing has), `trap_keeper`, `nasa`, `catch_thief`, `hidden_ambush`. Four more seed a die with something that is new each time: the lesson's sky, the gift of an encounter at sea, the page of a random text, the note in the secret cay's chest.
- `CreatureWorld.rng` starts at the constant 90 on every island. What spawns at landing rolls before anything has walked, so it is the same for everybody already. What spawns at a later hour rolls after the walking has spent the die.
- Lightning, the plane and the drone sort the players by network id and then roll which one; a scattered landing places them in that order.
- The run bot hides all of it: it calls `seed(run_seed)` itself, and the game never does.

How much it matters: a careful bot, alone, numbers 1 to 16, four sets of dice each. No number changed between landing and losing; two ended up to 26 seconds apart and two died of something else. A person fishes, sets traps and gets grabbed more than that bot does. The sea mattered far more, and that is done.

## Goals / Non-Goals

**Goals:** the same act, in the same place, the same number of times, gives the same answer to everybody with that number; quitting is not a second roll; the next roll somebody adds is caught if it is not seeded.

**Non-Goals:** the same luck for two people; moving any chance or count; the landing's animals (D4); proving that a run was honest.

## Decisions

- **D1. A roll is a hash, not a die that is passed around.** `RunDice.seed_for(run_seed, island, seat, action, nth)` is SHA-256 over `suerte|<run number>|<island>|<seat>|<action>|<nth>`, first 15 hexadecimal digits, as `IslandSeeds` does, and one generator is made from it, used and dropped. An act asks for its generator once and draws all it needs from it in order: a snare draws whether and then which, a fish trap whether and then how many. A die kept for the run and spent in order would make a cast change the next bite of a bad can.
- **D2. The key.** `island` is the island's place in the journey (at sea, the island left). `seat` is `PlayerBody.look_slot`, 0 to 3, which the host already deals and a reconnection keeps; `-` for what nobody does (a trap at dawn, the chest). `action` names the act: `cast`, `spear`, `line`, `grab`, `theft`, `lesson`, `page:<text>`, `effect:<thing>`, `group:<thing>`, `trap`, `nasa`, `chest`. (The gift of an encounter at sea is not one of them: it comes from the crossing's own number, `SeaDice`.) `nth` counts that act, on that island, by that seat, from 1. One count for each act and not one a player, or opening a can would change the next cast.
- **D3. An hour's own dice.** A spawn rule that names a phase of the day, has no `own_dice` and is not a patrol rolls its chance, count and places from a generator made for (run number, layout, creature, rule's place in the list, day, phase). Four rules do: `jejenes`, `mosquitos` (the first), `land_crab` and `seagull` (whose dice decide nothing). It is said in code by what the rule is and not by a tick in the file: `own_dice` would also turn the sand flies' chance into once a stay. *What changes in play:* with the die at 90 and unspent, the sandbar's first evening nearly always brought sand flies; now it is 0.6, as the file says. The number goes to the project's Duet chat, which owns difficulty, with the bot's count; the merge does not wait for it.
- **D4. The landing's animals stay on 90.** They are already the same for everybody. They are also nearly the same for every number (every reef island has its five picuas), which is a fault of balance and variety and not of fairness; giving them dice of their own moves how hard every island is and must be measured as that. Left out: this change's `tasks/` entry opens a box for it.
- **D5. The counts live in the run's record** (`RunRecord.rolls`), and so in what is kept of a run as it reached the island. Going on begins the island again and the counts with it: the same casts, the same answers. There is nothing to win by quitting, which matters in a daily and does no harm in any other run.
- **D6. Seats, by one function.** `CoopSession.bodies_by_seat()`: by `look_slot`, then by who joined first. Two people can hold one seat for up to 90 seconds (one dropped, one new), hence the second rule. The eight places that sort by network id and never roll stay as they are.
- **D7. A party gone on with sits again by who joins first**, because the file does not keep seats. Their fish may then differ from those of a party that did not stop. Accepted: nobody is promised the same luck, and a seat in the file would need a rule for who takes it when its owner does not come back.
- **D8. The test seam stays.** Six files have a `static var roll: Callable` that 32 test files set. It is asked first, as today. With no session, or a bare test rig, `RunDice` gives a generator seeded from `randi()`; it is the only file outside drawing, sound and words that are only shown that may ask the machine's dice.
- **D9. The first island waits.** `CreatureSpawner` begins with the run. Alone nothing changes. With friends, the sandbar was alive while the lobby filled: on number 1 a gull takes a sea grape off the sand in the first third of a second, so whoever waited longer started with less.
- **D10. `hash()` stays where it is** (57 places). It belongs to the version of Godot, so an upgrade moves them all at once; `la-serie` catches that. New dice use SHA-256.

## References

- **Shattered Pixel Dungeon** (`Random.pushGenerator`, used in `Level.create`, `Dungeon.seedCurDepth`; `Generator`'s decks): a floor is built from a generator pushed for it and popped after, and play afterwards is not seeded. Borrowed: dice made for one thing and thrown away. Rejected: leaving play unseeded, which is where we are today; there a daily's floors are equal and its fights are not.
- **Brogue CE** (`Math.c`, `rand_range`; `Rogue.h`, `RNG_SUBSTANTIVE` and `RNG_COSMETIC`, `assureCosmeticRNG`): two dice, one for what matters and one for what is only drawn, so drawing never moves the game. Borrowed: the split; our guard test's list is the cosmetic side. Rejected: one die for all that matters, spent in order; it works in a game of turns that is replayed key by key, not in one that runs in real time.
- **DCSS** (`random.h`, `rng::generator`, `rng::subgenerator`, `get_branch_generator`; `rng-type.h`): one die a branch, so what you do in one place does not change another. Borrowed: the place is part of the key. Rejected: dice spent in order within the branch.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Seeds": no wiki page speaks of one): nothing to borrow; a world there is lived in for weeks and nobody plays yours again.

## Risks / Trade-offs

- **A roll somebody can learn.** Whoever replays a number knows the third cast is a good one. That is a clave's charm and the daily has one counted try.
- **The island's place, not its name.** At a fork, two parties on different islands at place 3 share dice for their casts. Harmless: they are different beaches.
- **A client's own hints.** Nothing rolls on a client, and nothing about the next roll is sent.
- **The bot's numbers move once** when its own `seed()` goes (task 4.1). It is the last step so that one table can be compared with the one before.
