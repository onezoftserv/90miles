# Design: la-experiencia

## References

- **Shattered Pixel Dungeon** (`Badges.java`: `Badge` with `LOCAL`, `GLOBAL` and `JOURNAL` kinds, `Badges.unlock`, `HeroClass.isUnlocked`; `Rankings.java`; `Bones.java`). SPD's meta-progression is unlocks only: badges unlock hero classes and, after a win, challenges. The world never gets easier. Borrowed: the split between what a run earns locally and what the profile keeps, and "harder modes open after a win" (we already do it: el-recomendado). Rejected for this change: unlocks-only, because the run-bot shows our first runs are lost on islands 3 to 4, and our design promises the world meets a struggling player halfway.
- **Brogue CE** (`RogueMain.c`, the high-score list): no meta-progression at all; every run is equal. Rejected as a whole: §14 chose carry-over. Borrowed: the record of runs is a plain score list, so our profile keeps plain counts (runs, landings, furthest island), never a name.
- **DCSS** (`hiscores.cc`, `_show_morgue`): no meta-progression either; the morgue file is the memory of a run. Our libreta and its line on the next sandbar already play that part.
- **Don't Starve Together** (wiki: Skill Tree, Scrapbook, Death/DST, Skins; `docs/REFERENCE_DST.md` "Skill trees"): the account keeps skill-tree points earned by days survived, the scrapbook and skins; the world keeps nothing after a reset. Borrowed: progress belongs to the player's install (the account in DST), not to the world or the host. Rejected: a long grind of days per character; our steps are one per run.

## Decisions

1. **The world eases, it does not become easy.** The numbers are §14's: x0.97 drain per level (x0.784 at the cap, never under the x0.76 floor), +10 s patrol, +5 s downed, +1 driftwood and +1 coconut per island. They live in `experiencia_tuning.tres`, so tuning against people needs no script change.
2. **One level for the whole run: the host's.** The spec said each player's own level sets their downed timer. Changed: the host's level sets every player's, because a client's profile is its own file and the host must never trust a client-reported value (CLAUDE.md, multiplayer), and one number is easier to read on the summary. Recorded in the spec delta.
3. **Level moves on the run's end, per peer.** Each peer counts the run in its own profile from `LibretaKeeper.close_run`, the one place every peer already passes at a run's end. A client's level only matters when it hosts or plays solo.
4. **A landing takes two levels** (§14). A run that ends with the party landed is a win for every peer, also one whose own player died on the way: the party landed.
5. **Abandon counts nothing.** Quitting cannot be used to farm easing (dying gives more), and it cannot be used to dodge a win's tightening either (a win is only counted at the landing).
6. **Extras only where the island already lays the item.** One more driftwood goes on the island's driftwood cells; the coconut goes on the palms. A layout without either gets none, so no pick-up appears on a cell that was never meant for it. Off-graph layouts (the secret cay) get nothing.
7. **The patrol period is read again on clients.** A joiner builds its first island before it hears the world state, so `PatrolView.refresh` re-reads the period each time it is asked (cheap), and the shell re-applies the level to the bodies it already holds.
8. **Coexistence with the redesign thread.** The only `coop_session.gd` change is one `WORLD_STATE_TYPES` key, to keep merge conflicts with the in-run progression work small.

## The plan for the rest of the between-runs layer

Each is its own OpenSpec change and PR, in this order:

1. **la-experiencia** (this): the world's easing, the run count, the summary line.
2. **los-recuerdos**: keepsakes (§14 table) as `KeepsakeData` files, unlocked in the profile by events the game already has, chosen (at most 2) before a run, applied by the host. Keepsakes whose unlock needs something still unbuilt (La Vieja's quest, the storm key, the almendrón) get an unlock the game has today, recorded per keepsake.
3. **la-herencia**: carry-over: 50% of each skill's practice XP after a loss, 100% after a landing, never above level 3 unless a run earned it; recipes a run taught are kept.
4. **los-puntos**: one Experiencia point per island reached (banked, max 12), spent before a run on the §14 boosts.
5. **la-memoria**: a "Recuerdos" page on the title screen: level and its line, runs, landings, furthest island, keepsakes (unlocked and hints), points, the album count.
