# Design: sin-gasolina

## References
- **DCSS** (`crawl-ref/source/abyss.cc`: `banished`, `abyss_maybe_spawn_xp_exit`): being thrown into the Abyss takes the player out of the dungeon they were in, and the way out opens after they have been there a while. Borrowed: being carried off is a spell of bad luck with an end, not the end of the level. Rejected: a place to play meanwhile. A cell to escape from would be a second game for one player while the others wait on theirs.
- **Brogue CE** (`Monsters.c`, captives held by their captors): there the player frees a captive and gains a friend. We have that before the boat leaves (the 1 s hold at the dinghy). Nothing more borrowed.
- **Shattered Pixel Dungeon:** nothing captures the player. Nothing borrowed; no code was read for this.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Revival by a teammate"; wiki page "Telltale Heart"): a fallen friend is back within minutes, at a price, because the friends are there. Borrowed: minutes, not the rest of the level, and a price. Rejected: making the friends pay for it, since they did nothing.

## Decisions
1. **60 s, as data** (`sin_gasolina_tuning.tres`), counted from the boat leaving. The walk to the dinghy and the rest of the search come before it, and friends can free them all that time.
2. **The bag stays empty, but they come back having drunk** (thirst at least 70, hunger at least 50). An empty bag is what a capture costs, but thirst left as it was would make their friends pay for it.

   **And with a jabita, once an island** (2 milordos and a compote). Whoever sat out lost no water and landed at the next island as they were, a reserve nobody meant to give. Brought back, they drink for the rest of the stay from a bag with nothing in it, so from their friends'. The jabita is that stay's share. Once an island, or being caught would be a way to shop. Secret items lie on the landing beach, where they come back.
3. **A friend must be there to come back to.** With the others at sea or on the next shore, setting somebody down would leave them alone on an island with nothing.
4. **Not into another squad, nor into a raid** (`RestKeeper.island_threat`). The wait goes on until it is over.
5. **The boat does not go to port for it.** After a whole-party capture it does, for five minutes. Here that would make handing a friend over the cheapest way to launch by day.
6. **Riders rammed at sea are left as they were.** They left the island, and their crossing has already ended for them.
7. **The host decides.** Clients hear the time once and count it for the eye only; a joiner hears it on arrival.
8. **They stand on a landing cell nobody stands on.**

9. **A haul ends in 10 s, as data** (`PatrolData.haul_hold_s`). Long enough to see yourself aboard. Letting friends free them instead would mean swimming up to the boat that has just caught a swimmer.

## Measured
Four attentive bots, seeds 1 to 18, both ways with `la-lancha-espera` in:

| | without the return | with it |
|---|---|---|
| runs landed | 7 | 6 |
| player time sat out, caught or taken | 293 min of about 5,550 | 165 min of about 5,470 |
| middle spell, of those over a minute | 334 s | 188 s |
| longest | 1,577 s | 897 s |

Which seeds land changes both ways (5 and 9 only without it, 16 only with it), so 7 and 6 say no more than that it does not make the game easier. An earlier try with the thirst set to 70 and no jabita landed 3 of seeds 1 to 12, against 6. In seed 5 the return came one second before the last free player would have launched alone: three taken friends would have landed with that raft unharmed, and all four stayed on a dry island instead. That try is why the jabita exists.

What is left of the wait is the time in the dinghy while the squad still searches, when friends can free them. Bots do that seldom.

## Limits
- Whether the wait is short enough to stay and long enough to hurt needs people: `docs/PLAYTEST.md`, question 17.
