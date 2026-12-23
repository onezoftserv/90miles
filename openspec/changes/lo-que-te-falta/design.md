## Reference games

- **Shattered Pixel Dungeon** (`CatalogTab` in `windows/WndJournal.java`; `totalSeen`, `totalEntities` in `journal/Bestiary.java`): each heading of the journal has its seen of total, and people who are no enemy have headings beside the monsters. Borrowed: people are counted like places. Rejected: totals on the headings alone, since ours scroll out of sight.
- **DCSS** (`_get_unseen_branches` in `dgn-overview.cc`): the overview says where the entrance of a branch not found may be. Borrowed: say it where the way is chosen too, not only on a page.
- **Brogue CE** (`printDiscoveries` in `IO.c`): what is unknown is listed with its frequency. Rejected as in `lo-visto`: "hay veces que" is enough, and the odds are the generator's to change.
- **Don't Starve Together** (wiki, "Scrapbook"): an entry not learned yet still shows its shape. Borrowed: a hint says what the thing looks like from the shore, so the player knows it when they see it.

## Decisions

- **The note under the page, not another order of the lists.** Putting the ways off first would hide the cays, and a focus that jumps with the player's history cannot be foreseen. One line that never scrolls says that the second list exists.
- **No list of people yet, only how many.** A third list would start some 35 rows down. The number is enough to know that they are out there; the goals of `algo-que-querer` say where to find the ones that matter.
- **Who counts:** whoever remembers this player from run to run and waits on some cay. Captain Rodríguez waits on none, he is met by being caught, so he counts once met and is never one of those missing: no total asks for a capture. Whoever stood only on the secret cay would be left out the same way.
- **The hint comes after the cay and does not take its place.** It did for the guard's dinghy, which no cay offers. "En el cayo del faro hay otra manera de salir" is what the player can act on, and the hint tells this one from the other five.
- **A hint is a riddle that can be solved from the shore**: what one sees, and the least it asks for. The name stays the prize.
- **The page at the fork is about a cay the player knows.** One they have never stood on is new by its name, which the line before has just said. It says "hay veces que" because no run is sure to have the other face, and it never knows which one this run rolled.
- **Said twice**: three seconds after landing, long before anybody chooses, and when the reader turns the arrow to that cay, which is when it counts. Another player's turn does not say it, since each peer reads its own profile.
- **Solo**: everything reads one profile, offline. In a party each player reads their own, and nothing is sent.
