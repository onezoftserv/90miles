# Proposal: el-rastro

## Why

The DST study (engagement review row "El rastro"; set-piece idea 13) found that daytime on an island is empty once the pick-ups are taken: nothing asks the player to look at the ground and walk somewhere they did not plan to. It also asked for the hutía, a creature the bestiary names and the game did not have, although its roast (`hutia_cooked`) was already an item.

## What Changes

- **A trail of tracks on about three islands in four** (`TrailKeeper`, `resources/trail_tuning.tres`), worked out after the island is built from the layout's rows and the island's place in the journey, so every peer has the same trail with nothing sent and the island generator untouched. A trail is 3 to 5 marks along the walked way from a start to an end.
- **Found one after another, by day.** The first mark shows from the start. A living player who comes within 2 tiles of the newest mark finds the next. With the last mark found, coming within 2 tiles of the end ends the trail. At night the marks do not show and nothing is found. A squall washes the trail away for good. The host keeps the state and tells the clients.
- **What it ends in** is rolled with the trail (weights 3 : 2 : 2):
  - *A catch*: a **hutía** (new `creatures/hutia.tres`, "Jutía") is at the end from the moment the last mark is found.
  - *An ambush*: two raid crabs come out of the sand at whoever reached the end, and go home 15 s later.
  - *The cache*: on an island with a buried cache (tool-verbs), the trail ends at it.
- **The marks tell which.** Small paired paw prints for a catch, two rows of pinpricks for an ambush, a dragged furrow with a boot print for a cache. Nothing says so in words.
- **The hutía** (`PassiveFlee`, the bestiary's PASSIVE_FLEE behavior, which had no script): it stays where it is until it sees a player standing up within 4 tiles (6 running); a crouching player is never seen. It runs at 5 tiles/s, between a walk and a run, on dry land only. Run 9 tiles, or with no step left to take, it cowers for 3 s. Catching it is a 1 s hold in reach ("Atrapar"); with the cast net or the snare in hand it is a press ("Enredar", and the tool wears once). It pays 1 `hutia_raw` (new item), which cooks into the roast.

## Solo

A trail is followed, and a hutía caught, by one offline player: sneak up crouched, or run it down until it cowers, or use the net. The study's "corner it" takes two players on open sand; solo corners it only against water or rock, and the other three ways do not need a corner. Tests run with exactly 1 offline player (`test_el_rastro.gd`).

## Calls made without the owner (review after playing)

1. The trail's seed is the layout and the journey index, not the run seed: a client must be able to work the trail out before the host has said anything, as the buried caches do.
2. The hutía is put at the end when the last mark is found, not when the island loads, so it is where the trail says it is.
3. The study's boot prints to a guards' camp and slide marks to a crocodile are not built: there is no camp and no crocodile. The crab ambush stands in.
4. A finished or washed trail does not come back on that island.
5. The hutía and the marks are drawn from simple shapes; the raw hutía uses the roast's icon.
