# Proposal: sueno-acumulado

## Why

The DST study (engagement review row "Sueño acumulado"; combat row of the same name) asks for a way to deal with a creature that is neither running from it nor waiting it out: put it to sleep, at a price that rises. We have no combat, so the study's "a hit wakes it" becomes "noise wakes it".

## What Changes

- **Carnada dormilona** (`items/carnada_dormida.tres`): a raw fish stuffed with beach mushroom (`recipes/carnada_dormida.tres`: 1 raw fish + 1 `hongo_playa`, 8 s at the bench). It is not food: the player cannot eat it and a gull does not want it.
- **Feeding from the hand** (`Feeding`): a creature's `ITEM_FED` counters (they were in the data model and unused) name what it takes. With that item in hand the creature's prompt becomes "Echarle carnada a" and the press hands one over. A `SLEEP` response puts the creature to sleep for the counter's `duration_s`.
  - *Crab nest*: 240 s. Asleep it is not stirred by a walk (noisy-nests), and the island's raid does not start: the night's wait holds until it wakes.
  - *Fisherman's dog*: 120 s on bait, 30 s on any plain food.
  - *Reef shark*: 45 s. Nobody hands a shark anything: a creature that moves takes its bait itself from a player who comes within the counter's radius (4 tiles) with it in hand. A swimmer the shark circles, with the bait in hand, loses the bait and not the blood.
- **Shorter each time** (`CreatureData.sleep_repeat_factor`, `sleep_min_s`): each sleep of one creature lasts 0.6 of the one before, down to a floor (nest 30 s, dog 8 s, shark 10 s).
- **Noise wakes, hits do not exist.** A sleeper keeps its stir meter (noisy-nests) running: at the alert step it wakes. Running beside a sleeping nest, a horn beside a sleeping dog, swimming strokes beside a sleeping shark (a float is quiet). Woken, it starts from alert and has not yet swarmed.
- **Drawn**: three rising Z over the sleeper on every peer, from the synced `Creature.asleep`.

There is no crocodile in the game yet; one that gets an `ITEM_FED` to `SLEEP` counter in its file needs nothing more.

## Solo

Nothing here needs a teammate. One offline player makes the bait, carries it in hand and uses it. Tests run with exactly 1 offline player (`test_sueno_acumulado.gd`).

## Calls made without the owner (review after playing)

1. The bait is handed over, not dropped: the game has no way to put an item on the ground.
2. The shark takes the bait from the hand at 4 tiles, because a swimmer can never get within an interaction's one tile of it and live.
3. A sleeping nest puts its raid off; it does not cancel it. The night's wait goes on when the nest wakes.
4. The bait is made at the workbench, so not on a reef: carry it there.
5. The bait's icon is the raw fish's until it has its own.
