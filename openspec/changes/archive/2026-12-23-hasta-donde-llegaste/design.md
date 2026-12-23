## Reference games

- **Brogue CE** (`RogueMain.c`, `gameOver`; `IO.c`, `printHighScores`): a run ends on the list of runs, with the one just played in its own colour and the depth it reached. Borrowed: the newest run is placed against your own others at once. Rejected: the list itself, ranked by gold.
- **DCSS** (`hiscores.cc`, `hiscores_new_entry`, `hiscores_print_list`; `end.cc`): the same, ranked by points, scrolled to the newest entry. Rejected: points. A score would need weights for days, islands and people saved, and would reward staying on a safe island.
- **Shattered Pixel Dungeon** (`Rankings.java`, `submit`; `RankingsScene.java`, `Record`): the latest run gets a flare and shows its depth. Borrowed: the depth as the figure that matters. Ours is the mile, which the HUD already teaches on its journey row.
- **Don't Starve Together** (wiki: Death/DST; `docs/REFERENCE_DST.md`): a dead player goes on as a ghost in a world that goes on, so no run is weighed against another. Nothing to borrow.

## Decisions

- **The mile, not the island.** The HUD counts miles all run long, the title is a number of miles, and only miles can say "you were 6 from land".
- **Miles sailed count.** A death halfway through a crossing is halfway between two islands. A crossing that ended counts too, so a party the cutter sent back keeps the miles it had made. A detour to an island off the journey adds none.
- **The party's mile, each player's own record.** The mile is the run's, the same for everyone; the best is each install's.
- **What is said, in order**: landed (a player who died before the party landed is told that their people made it); stayed with the family; 20 miles or less from land; first run; further than ever; the same; 10 or less short of the best; the best. One remark, never two. Nearness to land beats a record because it is the better reason to go again, and the strip shows the record anyway.
- **An old profile** has no mile yet: it reads as its furthest island's, or 90 if it ever landed. Without this, everyone's next run would be a false record.
- **A run gone on with after a pause** knows the miles of its islands, not those of a crossing that failed before the pause. That only shows when a cutter sent the party back before it, so nothing was added to the save.
- **The raft sails out in under three seconds** and with "Reducir destellos" it is there at once. It waits while the landing card plays over the summary.
- **Solo.** One offline player gets all of it, with nothing sent. In co-op nothing is sent either: every peer knows the island and the crossing's clock.
